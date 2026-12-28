import { get } from "https://cdn.jsdelivr.net/gh/jscroot/api@0.0.7/croot.js";
import { setInnerText, onClick } from "https://cdn.jsdelivr.net/gh/jscroot/element@0.1.5/croot.js";

const GITHUB_REPO = "faidilzahpar/mapdroid";
const API_URL = `https://api.github.com/repos/${GITHUB_REPO}/releases/latest`;
const FALLBACK_APK_URL = `https://github.com/${GITHUB_REPO}/releases/latest/download/mapdroid-latest.apk`;
const FALLBACK_IPA_URL = `https://github.com/${GITHUB_REPO}/releases/latest/download/mapdroid-latest.ipa`;

let releaseLoaded = false;

function applyFallbackInfo(reasonText) {
  setInnerText("release-tag", "Latest");
  setInnerText("release-name", "MapDroid Latest");
  setInnerText("release-date", reasonText || "Lihat di GitHub Releases");
  setInnerText("apk-size", "Siap Unduh");
  setInnerText("ipa-size", "Siap Unduh");
  setInnerText("download-apk-sub", "Format APK • Android");
  setInnerText("download-ipa-sub", "Format IPA • iOS");

  const apkBtn = document.getElementById("download-apk-btn");
  const ipaBtn = document.getElementById("download-ipa-btn");
  if (apkBtn) apkBtn.href = FALLBACK_APK_URL;
  if (ipaBtn) ipaBtn.href = FALLBACK_IPA_URL;
}

function updateReleaseInfo(data) {
  releaseLoaded = true;

  if (!data || data.message) {
    applyFallbackInfo("Tautan unduh langsung aktif");
    return;
  }

  const tagName = data.tag_name || "Latest";
  const releaseName = data.name || tagName;

  setInnerText("release-tag", tagName);
  setInnerText("release-name", releaseName);

  if (data.published_at) {
    const formattedDate = new Date(data.published_at).toLocaleDateString("id-ID", {
      day: "numeric",
      month: "long",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit"
    });
    setInnerText("release-date", `${formattedDate} WIB`);
  } else {
    setInnerText("release-date", "Tersedia");
  }

  const assets = Array.isArray(data.assets) ? data.assets : [];
  const apkAsset =
    assets.find((asset) => asset.name.endsWith(".apk") && asset.name.includes(tagName)) ||
    assets.find((asset) => asset.name.endsWith(".apk"));
  const ipaAsset =
    assets.find((asset) => asset.name.endsWith(".ipa") && asset.name.includes(tagName)) ||
    assets.find((asset) => asset.name.endsWith(".ipa"));

  const apkBtn = document.getElementById("download-apk-btn");
  const ipaBtn = document.getElementById("download-ipa-btn");
  const directApkLink = document.getElementById("direct-apk-link");
  const directIpaLink = document.getElementById("direct-ipa-link");

  if (apkAsset) {
    if (apkBtn) apkBtn.href = apkAsset.browser_download_url;
    if (directApkLink) {
      directApkLink.href = apkAsset.browser_download_url;
      directApkLink.textContent = apkAsset.name;
    }
    const apkMb = (apkAsset.size / (1024 * 1024)).toFixed(1);
    setInnerText("apk-size", `${apkMb} MB`);
    setInnerText("download-apk-sub", `Versi ${tagName} • ${apkMb} MB`);
  } else {
    const directUrl = `https://github.com/${GITHUB_REPO}/releases/download/${tagName}/mapdroid-latest.apk`;
    if (apkBtn) apkBtn.href = directUrl;
    if (directApkLink) {
      directApkLink.href = directUrl;
      directApkLink.textContent = "mapdroid-latest.apk";
    }
    setInnerText("apk-size", "Siap Unduh");
    setInnerText("download-apk-sub", `Versi ${tagName} • APK`);
  }

  if (ipaAsset) {
    if (ipaBtn) ipaBtn.href = ipaAsset.browser_download_url;
    if (directIpaLink) {
      directIpaLink.href = ipaAsset.browser_download_url;
      directIpaLink.textContent = ipaAsset.name;
    }
    const ipaMb = (ipaAsset.size / (1024 * 1024)).toFixed(1);
    setInnerText("ipa-size", `${ipaMb} MB`);
    setInnerText("download-ipa-sub", `Versi ${tagName} • ${ipaMb} MB`);
  } else {
    const directUrl = `https://github.com/${GITHUB_REPO}/releases/download/${tagName}/mapdroid-latest.ipa`;
    if (ipaBtn) ipaBtn.href = directUrl;
    if (directIpaLink) {
      directIpaLink.href = directUrl;
      directIpaLink.textContent = "mapdroid-latest.ipa";
    }
    setInnerText("ipa-size", "Siap Unduh");
    setInnerText("download-ipa-sub", `Versi ${tagName} • IPA`);
  }

  if (data.body) {
    const notesElem = document.getElementById("release-body");
    const notesContainer = document.getElementById("release-notes-container");
    if (notesElem && notesContainer) {
      notesElem.textContent = data.body;
      notesContainer.style.display = "block";
    }
  }
}

// Guard against offline/rate-limited responses so fields never stay stuck on loading.
window.setTimeout(() => {
  if (!releaseLoaded) {
    applyFallbackInfo("Tautan rilis langsung aktif");
  }
}, 6000);

try {
  get(API_URL, updateReleaseInfo);
} catch (err) {
  console.warn("Gagal mengambil data rilis via JSCroot:", err);
  applyFallbackInfo("Tautan rilis langsung aktif");
}

onClick("download-apk-btn", () => {
  showToast("Mengunduh APK MapDroid (Android)...", "Buka file setelah unduhan selesai untuk menginstal.");
});

onClick("download-ipa-btn", () => {
  showToast("Mengunduh IPA MapDroid (iOS)...", "Pasang menggunakan AltStore, SideStore, atau Sideloadly.");
});

function showToast(title, subtitle) {
  const toast = document.getElementById("toast");
  const toastTitle = document.getElementById("toast-title");
  const toastSub = document.getElementById("toast-subtitle");
  if (toastTitle) toastTitle.textContent = title;
  if (toastSub) toastSub.textContent = subtitle;

  if (toast) {
    toast.classList.remove("opacity-0", "translate-y-4");
    toast.classList.add("opacity-100", "translate-y-0");
    window.setTimeout(() => {
      toast.classList.remove("opacity-100", "translate-y-0");
      toast.classList.add("opacity-0", "translate-y-4");
    }, 4000);
  }
}
