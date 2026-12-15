(() => {
  const phoneNumber = '6281563991640';
  const message = 'Halo Teras Sembako, saya ingin bertanya.';
  const link = document.createElement('a');

  link.className = 'chat-launcher';
  link.href = `https://wa.me/${phoneNumber}?text=${encodeURIComponent(message)}`;
  link.target = '_blank';
  link.rel = 'noopener noreferrer';
  link.setAttribute('aria-label', 'Hubungi Teras Sembako melalui WhatsApp');
  link.innerHTML = '<span aria-hidden="true">☏</span><span class="chat-launcher-label">Chat via WhatsApp</span>';

  const root = document.createElement('div');
  root.className = 'chat-widget';
  root.appendChild(link);
  document.body.appendChild(root);
})();
