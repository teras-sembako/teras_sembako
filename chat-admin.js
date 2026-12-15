(() => {
  const login = document.querySelector('.admin-login');
  const inbox = document.querySelector('.admin-inbox');
  const loginForm = document.querySelector('.admin-login-form');
  const loginError = document.querySelector('.admin-login .admin-error');
  const chatList = document.querySelector('.admin-chat-list');
  const emptyState = document.querySelector('.admin-empty');
  const conversation = document.querySelector('.admin-selected');
  const messagesElement = document.querySelector('.admin-messages');
  const errorElement = document.querySelector('.admin-selected .admin-error');
  const compose = document.querySelector('.admin-compose');
  const textInput = document.querySelector('.admin-text');
  const fileInput = document.querySelector('.admin-file');
  const fileName = document.querySelector('.admin-file-name');
  window.initializeChatEmojiPicker(compose);
  const seenMessages = new Set();
  let selectedChat = '';
  let socket;

  function showError(element, message) {
    element.textContent = message;
    element.hidden = !message;
  }

  function appendMessage(message) {
    if (message.chatId !== selectedChat || seenMessages.has(message.id)) return;
    seenMessages.add(message.id);
    const item = document.createElement('article');
    item.className = `chat-message ${message.sender === 'admin' ? 'chat-message-own' : ''}`;
    const sender = document.createElement('strong');
    sender.textContent = message.sender === 'admin' ? 'Admin toko' : 'Pelanggan';
    item.appendChild(sender);
    if (message.text) {
      const content = document.createElement('p');
      content.textContent = message.text;
      item.appendChild(content);
    }
    if (message.file) {
      const link = document.createElement('a');
      link.href = `/api/files/${encodeURIComponent(message.file.id)}`;
      link.target = '_blank';
      link.rel = 'noopener';
      link.textContent = `${message.file.type.startsWith('image/') ? 'Lihat gambar: ' : 'Unduh file: '}${message.file.name}`;
      item.appendChild(link);
      if (message.file.type.startsWith('image/')) {
        const image = document.createElement('img');
        image.src = link.href;
        image.alt = message.file.name;
        image.loading = 'lazy';
        item.appendChild(image);
      }
    }
    const time = document.createElement('time');
    time.dateTime = message.createdAt;
    time.textContent = new Date(message.createdAt).toLocaleString('id-ID');
    item.appendChild(time);
    messagesElement.appendChild(item);
    messagesElement.scrollTop = messagesElement.scrollHeight;
  }

  async function loadChats() {
    const response = await window.fetchChatApi('/api/admin/chats');
    const result = await window.readChatApiResponse(response, 'Daftar percakapan gagal dimuat.');
    chatList.replaceChildren();
    if (!result.chats.length) {
      const note = document.createElement('p');
      note.className = 'admin-no-chats';
      note.textContent = 'Belum ada pesan dari pelanggan.';
      chatList.appendChild(note);
    }
    result.chats.forEach(chat => {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = `admin-chat-item ${chat.chatId === selectedChat ? 'is-selected' : ''}`;
      const summary = document.createElement('strong');
      summary.textContent = 'Pelanggan';
      const lastMessage = document.createElement('span');
      lastMessage.textContent = chat.lastMessage || 'Lampiran';
      const time = document.createElement('time');
      time.textContent = chat.updatedAt ? new Date(chat.updatedAt).toLocaleString('id-ID') : '';
      button.append(summary, lastMessage, time);
      button.addEventListener('click', () => selectChat(chat.chatId));
      chatList.appendChild(button);
    });
  }

  async function selectChat(chatId) {
    selectedChat = chatId;
    seenMessages.clear();
    messagesElement.replaceChildren();
    emptyState.hidden = true;
    conversation.hidden = false;
    showError(errorElement, '');
    try {
      const response = await window.fetchChatApi(`/api/messages?chatId=${encodeURIComponent(chatId)}`);
      const result = await window.readChatApiResponse(response, 'Riwayat chat gagal dimuat.');
      if (selectedChat === chatId) result.messages.forEach(appendMessage);
      await loadChats();
    } catch (error) {
      showError(errorElement, error.message);
    }
  }

  async function showInbox() {
    login.hidden = true;
    inbox.hidden = false;
    socket = window.io();
    socket.on('message:new', appendMessage);
    socket.on('chats:update', loadChats);
    socket.on('connect_error', () => showError(errorElement, 'Tidak dapat terhubung ke chat realtime. Pastikan server Node.js dan Socket.IO aktif.'));
    try {
      await loadChats();
    } catch (error) {
      showError(errorElement, error.message);
    }
  }

  async function checkSession() {
    try {
      const response = await window.fetchChatApi('/api/admin/session');
      if (response.ok) {
        await showInbox();
      } else {
        inbox.hidden = true;
        login.hidden = false;
      }
    } catch (error) {
      inbox.hidden = true;
      login.hidden = false;
      showError(loginError, error.message);
    }
  }

  loginForm.addEventListener('submit', async event => {
    event.preventDefault();
    showError(loginError, '');
    const button = loginForm.querySelector('button');
    button.disabled = true;
    try {
      const response = await window.fetchChatApi('/api/admin/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ password: document.getElementById('admin-password').value })
      });
      const result = await window.readChatApiResponse(response, 'Login gagal.');
      loginForm.reset();
      await showInbox();
    } catch (error) {
      showError(loginError, error.message);
    } finally {
      button.disabled = false;
    }
  });

  document.querySelector('.admin-logout').addEventListener('click', async () => {
    await fetch('/api/admin/logout', { method: 'POST' });
    if (socket) socket.disconnect();
    selectedChat = '';
    inbox.hidden = true;
    login.hidden = false;
  });

  fileInput.addEventListener('change', () => {
    fileName.textContent = fileInput.files.length ? fileInput.files[0].name : '';
    fileName.hidden = !fileInput.files.length;
  });

  compose.addEventListener('submit', async event => {
    event.preventDefault();
    if (!selectedChat) return;
    const text = textInput.value.trim();
    const file = fileInput.files[0];
    if (!text && !file) return;
    const data = new FormData();
    data.append('chatId', selectedChat);
    if (text) data.append('text', text);
    if (file) data.append('file', file);
    const button = compose.querySelector('button');
    button.disabled = true;
    showError(errorElement, '');
    try {
      const response = await window.fetchChatApi('/api/messages', { method: 'POST', body: data });
      const result = await window.readChatApiResponse(response, 'Balasan gagal dikirim.');
      appendMessage(result.message);
      textInput.value = '';
      fileInput.value = '';
      fileName.textContent = '';
      fileName.hidden = true;
      await loadChats();
    } catch (error) {
      showError(errorElement, error.message);
    } finally {
      button.disabled = false;
      textInput.focus();
    }
  });

  checkSession();
})();
