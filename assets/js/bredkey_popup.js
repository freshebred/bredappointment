// If a browser blocks popups, the anchor follows the full-page sign-in route.
let signInWindow;
document.addEventListener("click", (event) => {
  const link = event.target.closest?.("[data-bredkey-login]");
  if (!link || event.defaultPrevented || event.button !== 0 ||
      event.metaKey || event.ctrlKey || event.altKey || event.shiftKey) return;

  const popup = window.open("/auth/bredkey?popup=1", "bredkey-sign-in", "popup,width=520,height=720");
  if (popup) {
    event.preventDefault();
    signInWindow = popup;
    popup.focus();
  }
});
window.addEventListener("message", (event) => {
  if (signInWindow && event.source === signInWindow && event.origin === window.location.origin &&
      event.data === "bredkey:complete") {
    window.location.assign("/dashboard");
  }
});
