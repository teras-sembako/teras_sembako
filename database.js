const fs = require('node:fs');
const path = require('node:path');
const initSqlJs = require('sql.js');

const schema = `
  create table if not exists customer_accounts (
    id text primary key,
    full_name text not null,
    username text,
    email text,
    phone text,
    password_hash text not null,
    created_at text not null
  );
  create table if not exists products (
    id text primary key,
    position integer not null,
    name text not null,
    category text not null,
    unit text not null,
    price integer not null check (price > 0),
    stock integer not null default 100 check (stock >= 0),
    image_url text not null
  );

  create table if not exists promotions (
    id integer primary key check (id = 1),
    title text not null,
    caption text not null,
    image_url text not null
  );

  create table if not exists testimonials (
    id text primary key,
    customer_id text not null,
    name text not null,
    rating integer not null check (rating between 1 and 5),
    message text not null,
    created_at text not null
  );
  create index if not exists testimonials_created_idx
    on testimonials (created_at desc);

  create table if not exists data_migrations (
    name text primary key,
    completed_at text not null
  );
`;

function requiredText(value, field) {
  if (typeof value !== 'string' || !value.trim()) {
    throw new Error(`Data lama tidak valid: ${field} wajib diisi.`);
  }
  return value;
}

function nullableText(value) {
  return typeof value === 'string' && value.trim() ? value : null;
}

async function readCatalog(databasePath) {
  if (!fs.existsSync(databasePath)) return null;

  const SQL = await initSqlJs();
  const database = new SQL.Database(new Uint8Array(fs.readFileSync(databasePath)));
  const query = statement => {
    const prepared = database.prepare(statement);
    try {
      const rows = [];
      while (prepared.step()) rows.push(prepared.getAsObject());
      return rows;
    } finally {
      prepared.free();
    }
  };

  try {
    const products = query(
      `select id, name, category, unit, price, stock, image_url as img
       from products order by position, rowid`
    );
    const [promotion] = query(
      'select title, caption, image_url as img from promotions where id = 1'
    );
    return promotion ? { products, promotion } : null;
  } finally {
    database.close();
  }
}

async function openDatabase({ databasePath, legacyPaths, defaultCatalog }) {
  const SQL = await initSqlJs();
  fs.mkdirSync(path.dirname(databasePath), { recursive: true });

  const needsTargetFile = !fs.existsSync(databasePath);
  const initialDatabasePath = fs.existsSync(databasePath)
    ? databasePath
    : legacyPaths.database && fs.existsSync(legacyPaths.database)
      ? legacyPaths.database
      : null;
  let database = initialDatabasePath
    ? new SQL.Database(new Uint8Array(fs.readFileSync(initialDatabasePath)))
    : new SQL.Database();

  const execute = (statement, values = []) => database.run(statement, values);
  const query = (statement, values = []) => {
    const prepared = database.prepare(statement);
    try {
      prepared.bind(values);
      const rows = [];
      while (prepared.step()) rows.push(prepared.getAsObject());
      return rows;
    } finally {
      prepared.free();
    }
  };
  const persist = () => {
    const temporaryPath = `${databasePath}.${process.pid}.${Date.now()}.tmp`;
    try {
      const exported = Buffer.from(database.export());
      const pageSize = exported.readUInt16BE(16) || 65536;
      const pageCount = exported.readUInt32BE(28);
      if (
        exported.subarray(0, 16).toString('ascii') !== 'SQLite format 3\u0000' ||
        exported.length !== pageSize * pageCount
      ) {
        throw new Error('Ekspor database SQLite tidak lengkap.');
      }
      fs.writeFileSync(temporaryPath, exported, { flag: 'wx' });
      fs.renameSync(temporaryPath, databasePath);
    } catch (error) {
      try {
        fs.unlinkSync(temporaryPath);
      } catch (cleanupError) {
        if (cleanupError.code !== 'ENOENT') {
          console.error('File database sementara gagal dibersihkan:', cleanupError);
        }
      }
      throw error;
    }
  };
  const transaction = action => {
    const snapshot = database.export();
    try {
      execute('begin immediate');
      action();
      execute('commit');
      persist();
    } catch (error) {
      try {
        execute('rollback');
      } catch {}
      database.close();
      database = new SQL.Database(snapshot);
      throw error;
    }
  };

  const schemaBefore = new Set(query(
    `select type || ':' || name as item
     from sqlite_master where type in ('table', 'index')`
  ).map(row => row.item));
  database.exec(schema);
  const productColumns = query('pragma table_info(products)');
  const stockChanged = !productColumns.some(column => column.name === 'stock');
  if (stockChanged) {
    database.exec('alter table products add column stock integer not null default 100 check (stock >= 0)');
  }

  const usernameColumn = query('pragma table_info(customer_accounts)')
    .find(column => column.name === 'username');
  if (usernameColumn && usernameColumn.notnull) {
    transaction(() => {
      execute(`create table customer_accounts_migrated (
        id text primary key,
        full_name text not null,
        username text,
        email text,
        phone text,
        password_hash text not null,
        created_at text not null
      )`);
      execute(
        `insert into customer_accounts_migrated
         (id, full_name, username, email, phone, password_hash, created_at)
         select id, full_name, username, email, phone, password_hash, created_at
         from customer_accounts`
      );
      execute('drop table customer_accounts');
      execute('alter table customer_accounts_migrated rename to customer_accounts');
    });
  }
  database.exec(`
    create unique index if not exists customer_accounts_username_idx
      on customer_accounts (lower(username)) where username is not null;
    create unique index if not exists customer_accounts_email_idx
      on customer_accounts (lower(email)) where email is not null;
    create unique index if not exists customer_accounts_phone_idx
      on customer_accounts (phone) where phone is not null;
  `);
  const schemaChanged = query(
    `select type || ':' || name as item
     from sqlite_master where type in ('table', 'index')`
  ).some(row => !schemaBefore.has(row.item));

  const importJsonOnce = (name, filename, importData) => {
    if (!filename || !fs.existsSync(filename)) return;
    if (query('select name from data_migrations where name = ?', [name]).length) return;

    let data;
    try {
      data = JSON.parse(fs.readFileSync(filename, 'utf8'));
    } catch (error) {
      throw new Error(`Gagal membaca data lama ${filename}: ${error.message}`);
    }

    transaction(() => {
      importData(data);
      execute(
        'insert into data_migrations (name, completed_at) values (?, ?)',
        [name, new Date().toISOString()]
      );
    });
  };

  const insertCatalog = value => {
    if (!value || !Array.isArray(value.products) || !value.promotion) {
      throw new Error('Format data katalog lama tidak valid.');
    }
    value.products.forEach((product, position) => {
      if (
        !product ||
        typeof product.id !== 'string' ||
        typeof product.name !== 'string' ||
        typeof product.category !== 'string' ||
        typeof product.unit !== 'string' ||
        !Number.isSafeInteger(product.price) ||
        product.price < 1 ||
        typeof product.img !== 'string'
      ) {
        throw new Error('Data produk lama tidak valid.');
      }
      execute(
        `insert or ignore into products
         (id, position, name, category, unit, price, stock, image_url)
         values (?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          product.id,
          position,
          product.name,
          product.category,
          product.unit,
          product.price,
          Number.isSafeInteger(product.stock) && product.stock >= 0 ? product.stock : 100,
          product.img
        ]
      );
    });
    const promotion = value.promotion;
    execute(
      `insert or ignore into promotions (id, title, caption, image_url)
       values (1, ?, ?, ?)`,
      [
        requiredText(promotion.title, 'judul promosi'),
        typeof promotion.caption === 'string' ? promotion.caption : '',
        requiredText(promotion.img, 'gambar promosi')
      ]
    );
  };

  const accountFiles = [
    ['legacy-customers-root', legacyPaths.customers],
    ['legacy-customers-data', legacyPaths.dataCustomers]
  ];
  accountFiles.forEach(([migrationName, filename]) => {
    importJsonOnce(migrationName, filename, accounts => {
      if (!Array.isArray(accounts)) throw new Error('Format data akun lama tidak valid.');
      accounts.forEach(account => {
        const fullName = typeof account.fullName === 'string' && account.fullName.trim()
          ? account.fullName
          : [account.firstName, account.lastName].filter(value => typeof value === 'string' && value.trim()).join(' ');
        const password = typeof account.password === 'string'
          ? account.password
          : typeof account.passwordSalt === 'string' && typeof account.passwordHash === 'string'
            ? `${account.passwordSalt}:${account.passwordHash}`
            : null;
        execute(
          `insert or ignore into customer_accounts
           (id, full_name, username, email, phone, password_hash, created_at)
           values (?, ?, ?, ?, ?, ?, ?)`,
          [
            requiredText(account.id, 'ID pelanggan'),
            requiredText(fullName, 'nama pelanggan'),
            nullableText(account.username),
            nullableText(account.email),
            nullableText(account.phone),
            requiredText(password, 'hash password pelanggan'),
            requiredText(account.createdAt, 'tanggal pembuatan akun')
          ]
        );
      });
    });
  });

  importJsonOnce('legacy-catalog', legacyPaths.catalog, insertCatalog);
  if (!query('select id from promotions where id = 1').length) {
    transaction(() => insertCatalog(defaultCatalog));
  }

  importJsonOnce('legacy-testimonials', legacyPaths.testimonials, records => {
    if (!Array.isArray(records)) throw new Error('Format data testimoni lama tidak valid.');
    records.forEach(record => {
      if (
        !record ||
        typeof record.id !== 'string' ||
        typeof record.customerId !== 'string' ||
        typeof record.name !== 'string' ||
        !Number.isInteger(record.rating) ||
        record.rating < 1 ||
        record.rating > 5 ||
        typeof record.message !== 'string' ||
        typeof record.createdAt !== 'string'
      ) {
        throw new Error('Data testimoni lama tidak valid.');
      }
      execute(
        `insert or ignore into testimonials
         (id, customer_id, name, rating, message, created_at)
         values (?, ?, ?, ?, ?, ?)`,
        [record.id, record.customerId, record.name, record.rating, record.message, record.createdAt]
      );
    });
  });

  if (schemaChanged || stockChanged || needsTargetFile) persist();

  return {
    loadCustomers() {
      return query(
        `select id, full_name as fullName, username, email, phone,
                password_hash as password, created_at as createdAt
         from customer_accounts order by rowid`
      );
    },
    insertCustomer(customer) {
      transaction(() => execute(
        `insert into customer_accounts
         (id, full_name, username, email, phone, password_hash, created_at)
         values (?, ?, ?, ?, ?, ?, ?)`,
        [
          customer.id,
          customer.fullName,
          customer.username,
          customer.email || null,
          customer.phone || null,
          customer.password,
          customer.createdAt
        ]
      ));
    },
    loadCatalog() {
      const products = query(
        `select id, name, category, unit, price, stock, image_url as img
         from products order by position, rowid`
      );
      const [promotion] = query(
        'select title, caption, image_url as img from promotions where id = 1'
      );
      return { products, promotion };
    },
    saveCatalog(catalog) {
      transaction(() => {
        execute('delete from products');
        catalog.products.forEach((product, position) => {
          execute(
            `insert into products
             (id, position, name, category, unit, price, stock, image_url)
             values (?, ?, ?, ?, ?, ?, ?, ?)`,
            [
              product.id,
              position,
              product.name,
              product.category,
              product.unit,
              product.price,
              Number.isSafeInteger(product.stock) && product.stock >= 0 ? product.stock : 0,
              product.img
            ]
          );
        });
        execute(
          `insert into promotions (id, title, caption, image_url)
           values (1, ?, ?, ?)
           on conflict (id) do update set
             title = excluded.title,
             caption = excluded.caption,
             image_url = excluded.image_url`,
          [catalog.promotion.title, catalog.promotion.caption, catalog.promotion.img]
        );
      });
    },
    loadTestimonials() {
      return query(
        `select id, customer_id as customerId, name, rating, message,
                created_at as createdAt
         from testimonials order by created_at desc, rowid desc limit 200`
      );
    },
    insertTestimonial(testimonial) {
      transaction(() => {
        execute(
          `insert into testimonials
           (id, customer_id, name, rating, message, created_at)
           values (?, ?, ?, ?, ?, ?)`,
          [
            testimonial.id,
            testimonial.customerId,
            testimonial.name,
            testimonial.rating,
            testimonial.message,
            testimonial.createdAt
          ]
        );
        execute(
          `delete from testimonials
           where id in (
             select id from testimonials
             order by created_at desc, rowid desc limit -1 offset 200
           )`
        );
      });
    },
    close() {
      database.close();
    }
  };
}

module.exports = { openDatabase, readCatalog };
