(() => {
  const dialog = document.getElementById("lightbox");
  const lightboxImg = document.getElementById("lightbox-img");
  const lightboxCaption = document.getElementById("lightbox-caption");

  if (!dialog || !lightboxImg || !lightboxCaption) return;

  for (const trigger of document.querySelectorAll(".lightbox-trigger")) {
    trigger.addEventListener("click", () => {
      const fullSrc = trigger.getAttribute("data-full") || "";
      const caption = trigger.getAttribute("data-caption") || "Pratinjau Gambar";
      lightboxImg.src = fullSrc;
      lightboxImg.alt = caption;
      lightboxCaption.textContent = caption;
      dialog.showModal();
    });
  }

  dialog.addEventListener("close", () => {
    dialog.returnValue = "";
  });

  // Progressive enhancement fallback for light-dismiss when <dialog closedby="any"> is unsupported (e.g. Safari)
  if (!("closedBy" in HTMLDialogElement.prototype)) {
    const isOutside = (e) => {
      const r = dialog.getBoundingClientRect();
      return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
    };
    let pressedOutside = false;
    dialog.addEventListener("pointerdown", (e) => {
      pressedOutside = isOutside(e);
    });
    dialog.addEventListener("pointerup", (e) => {
      if (pressedOutside && isOutside(e)) dialog.close();
    });
  }
})();
