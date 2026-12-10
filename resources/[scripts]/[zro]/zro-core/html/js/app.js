// ZIRØ notifications for QBCore.Functions.Notify.
// Same NUI message as before: { action: 'notify', type, length, text, caption }.
// Top center, stacking down. The same message twice in a row bumps a counter instead of stacking.
import { registerWindowMethods } from "./testing.js";
import { isEnvBrowser } from "./utils.js";
import { DEV_MODE, fetchNotifyConfig, NOTIFY_CONFIG } from "./config.js";

const MAX_VISIBLE = 5;
const stack = document.getElementById("zro-notify-stack");
const live = new Map(); // key -> notification

// Material icon names from the old config, as Font Awesome
const MATERIAL_TO_FA = {
  task_alt: "fa-solid fa-check",
  done: "fa-solid fa-check",
  notifications: "fa-solid fa-bell",
  info: "fa-solid fa-info",
  warning: "fa-solid fa-exclamation",
  dangerous: "fa-solid fa-exclamation",
  error: "fa-solid fa-exclamation",
  local_police: "fa-solid fa-shield-halved",
};

const TYPE_ICON = {
  success: "fa-solid fa-check",
  primary: "fa-solid fa-bell",
  inform: "fa-solid fa-bell",
  error: "fa-solid fa-exclamation",
  warning: "fa-solid fa-exclamation",
  police: "fa-solid fa-shield-halved",
  ambulance: "fa-solid fa-truck-medical",
};

const iconFor = (type) => {
  const variant = NOTIFY_CONFIG?.VariantDefinitions?.[type];
  const icon = variant?.icon;
  if (icon && icon.includes("fa-")) return icon;
  if (icon && MATERIAL_TO_FA[icon]) return MATERIAL_TO_FA[icon];
  return TYPE_ICON[type] || TYPE_ICON.primary;
};

const ring = () =>
  '<svg class="zn-ring" viewBox="-20 -20 40 40" aria-hidden="true">' +
  '<circle class="zn-ticks" r="17"/>' +
  '<circle class="zn-arcs" r="19"/>' +
  '<circle class="zn-arcs zn-arcs-2" r="19"/>' +
  "</svg>";

const build = (type, text, caption) => {
  const slot = document.createElement("div");
  slot.className = "zn-slot";
  slot.innerHTML =
    `<div class="zn zn-${type}">` +
    '<div class="zn-badge">' + ring() + '<div class="zn-diamond"><i></i></div></div>' +
    '<div class="zn-body"><div class="zn-text"></div><div class="zn-caption"></div></div>' +
    '<span class="zn-count"></span>' +
    '<div class="zn-timer"></div>' +
    "</div>";
  const card = slot.firstElementChild;
  card.querySelector(".zn-diamond i").className = iconFor(type);
  card.querySelector(".zn-text").textContent = text;
  const cap = card.querySelector(".zn-caption");
  if (caption) cap.textContent = caption;
  else cap.remove();
  return slot;
};

const dismiss = (note) => {
  if (note.closing) return;
  note.closing = true;
  clearTimeout(note.timer);
  live.delete(note.key);
  note.slot.classList.add("zn-out");
  setTimeout(() => note.slot.remove(), 420);
};

const startTimer = (note, length) => {
  clearTimeout(note.timer);
  const bar = note.slot.querySelector(".zn-timer");
  bar.style.animation = "none";
  void bar.offsetWidth; // restart the animation
  bar.style.animation = "";
  bar.style.setProperty("--zn-dur", `${length}ms`);
  note.timer = setTimeout(() => dismiss(note), length);
};

const show = ({ type, length, text, caption }) => {
  type = typeof type === "string" && type !== "" ? type : "primary";
  if (type === "inform") type = "primary";
  length = Number(length) > 0 ? Number(length) : 5000;
  text = text == null ? "" : String(text);
  caption = caption && caption !== "Placeholder" ? String(caption) : "";

  const key = `${type}|${text}|${caption}`;
  const same = live.get(key);
  if (same) {
    same.count += 1;
    const badge = same.slot.querySelector(".zn-count");
    badge.textContent = `x${same.count}`;
    badge.classList.remove("zn-bump");
    void badge.offsetWidth;
    badge.classList.add("zn-bump");
    startTimer(same, length);
    return;
  }

  const slot = build(type, text, caption);
  const note = { key, slot, count: 1, timer: null, closing: false };
  live.set(key, note);
  stack.appendChild(slot);
  startTimer(note, length);

  const open = [...live.values()];
  if (open.length > MAX_VISIBLE) dismiss(open[0]);
};

window.addEventListener("message", ({ data }) => {
  if (data?.action !== "notify") return;
  if (!NOTIFY_CONFIG) fetchNotifyConfig(); // icons fall back to the type until it arrives
  show(data);
});

if (DEV_MODE || isEnvBrowser()) {
  registerWindowMethods();
}
