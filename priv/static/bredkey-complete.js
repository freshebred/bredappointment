if (window.opener) {
  window.opener.postMessage("bredkey:complete", window.location.origin);
  window.close();
}
