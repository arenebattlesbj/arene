"""Prépare les images générées (logo, coupes, cadeaux, badges…) pour l'application Flutter.

Usage : python3 art/images/preparer.py
Lit __Maquette__/images/*.png, découpe les planches en objets, rend le fond bleu nuit transparent
sans perdre les lueurs (« couleur vers transparence »), recadre, puis écrit des WebP légers dans
apps/mobile/assets/images/.
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

RACINE = Path(__file__).resolve().parents[2]
SOURCE = RACINE / "__Maquette__" / "images"
CIBLE = RACINE / "apps" / "mobile" / "assets" / "images"

# Planche → (colonnes, rangées, noms dans l'ordre de lecture, dossier, taille de sortie en pixels).
PLANCHES = {
    "coupes-planche": (2, 2, ["vainqueur-bataille", "coupe-supporters", "champion-saison", "heure-du-verdict"], "coupes", 512),
    "icones-planche": (3, 2, ["piece-credit", "vote", "defi-flash", "serie", "gel-de-serie", "flair"], "icones", 256),
    "cadeaux-planche": (3, 3, ["applaudissements", "tambour", "flamme-du-camp", "projecteur", "ola", "echarpe",
                               "couronne", "trophee-or", "grande-arene"], "cadeaux", 256),
    "badges-planche": (3, 3, ["createur-premiere-victoire", "createur-remontee", "createur-invaincu",
                              "votant-voix-decisive", "votant-serie", "votant-oracle",
                              "tribu-plus-grand-cri", "tribu-championne", "tribu-fidele"], "badges", 256),
    "emblemes-planche": (3, 1, ["createur", "votant", "champion"], "emblemes", 128),
}
# Objets plus grands que leur case dans la planche d'origine : cadre sur mesure (x0, y0, x1, y1), sans bande rognée.
CADRES = {"cadeaux-planche": {"grande-arene": (775, 880, 1240, 1175)}}
# Seuil de transparence : plus haut quand le fond de la planche est granuleux.
SEUILS = {"badges-planche": 0.16, "emblemes-planche": 0.12}
FONDS = {"fond-lancement": "lancement", "fond-ceremonie": "ceremonie"}


def fond_estime(rgb: np.ndarray) -> np.ndarray:
    """Couleur du fond : médiane des quatre coins."""
    h, w, _ = rgb.shape
    k = max(4, min(h, w) // 40)
    coins = np.concatenate([rgb[:k, :k], rgb[:k, -k:], rgb[-k:, :k], rgb[-k:, -k:]]).reshape(-1, 3)
    return np.median(coins, axis=0)


def couleur_vers_transparence(rgb: np.ndarray, fond: np.ndarray, seuil: float = 0.06) -> np.ndarray:
    """Retire la couleur du fond (comme « couleur vers alpha » de GIMP) : les lueurs deviennent translucides."""
    p, b = rgb / 255.0, fond / 255.0
    haut = np.where(p > b, (p - b) / np.maximum(1 - b, 1e-6), 0)
    bas = np.where(p < b, (b - p) / np.maximum(b, 1e-6), 0)
    alpha = np.clip(np.maximum(haut, bas).max(axis=2), 0, 1)
    alpha = np.where(alpha < seuil, 0, alpha)  # efface le léger dégradé (ou le grain) du fond
    a = np.maximum(alpha, 1e-6)[..., None]
    couleur = np.clip((p - b) / a + b, 0, 1)
    return np.dstack([couleur * 255, alpha * 255]).astype(np.uint8)


def avec_detourage(rgb: np.ndarray, fond: np.ndarray, masque: Image.Image) -> np.ndarray:
    """Applique un masque de détourage et retire, sur les bords, la teinte du fond mêlée à l'objet."""
    a = np.asarray(masque).astype(float) / 255
    a = np.clip((a - 0.5) * 1.3 + 0.5, 0, 1)  # bord un peu plus net : le masque a été agrandi
    p, b = rgb / 255.0, fond / 255.0
    couleur = np.where(a[..., None] > 0.02, (p - (1 - a[..., None]) * b) / np.maximum(a[..., None], 0.02), p)
    return np.dstack([np.clip(couleur, 0, 1) * 255, a * 255]).astype(np.uint8)


def recadrer(rgba: Image.Image, taille: int) -> Image.Image:
    """Recadre sur l'objet, le centre dans un carré avec une petite marge, puis réduit."""
    boite = rgba.getchannel("A").point(lambda v: 255 if v > 48 else 0).getbbox() or (0, 0, *rgba.size)
    objet = rgba.crop(boite)
    cote = int(max(objet.size) * 1.12)
    carre = Image.new("RGBA", (cote, cote), (0, 0, 0, 0))
    carre.paste(objet, ((cote - objet.width) // 2, (cote - objet.height) // 2))
    return carre.resize((taille, taille), Image.LANCZOS)


def main() -> None:
    for planche, (cols, rangs, noms, dossier, taille) in PLANCHES.items():
        image = Image.open(SOURCE / f"{planche}.png").convert("RGB")
        rgb = np.asarray(image).astype(float)
        fond = fond_estime(rgb)
        w, h = image.size
        detour = SOURCE / f"{planche}-removebg-preview.png"
        if detour.exists():
            # Découpe de remove.bg (petite) appliquée à l'image d'origine (grande) : net et propre.
            pleine = avec_detourage(rgb, fond, Image.open(detour).getchannel("A").resize((w, h), Image.LANCZOS))
        else:
            pleine = None
        (CIBLE / dossier).mkdir(parents=True, exist_ok=True)
        for i, nom in enumerate(noms):
            c, r = i % cols, i // cols
            cadre = CADRES.get(planche, {}).get(nom)
            if cadre:
                x0, y0, x1, y1 = cadre
                zone = (slice(y0, y1), slice(x0, x1))
            else:
                zone = (slice(r * h // rangs, (r + 1) * h // rangs), slice(c * w // cols, (c + 1) * w // cols))
            if pleine is not None:
                rgba = pleine[zone].copy()
            else:
                rgba = couleur_vers_transparence(rgb[zone], fond, SEUILS.get(planche, 0.06))
                # Ne garde que l'objet et sa lueur proche : le grain lointain du fond disparaît.
                masque = Image.fromarray(((rgba[..., 3] > 90) * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(7))
                for _ in range(3):
                    masque = masque.filter(ImageFilter.MaxFilter(9))
                rgba[..., 3] = rgba[..., 3] * (np.asarray(masque) > 0)
            if not cadre:
                # Efface une bande au bord de la case : les objets voisins y dépassent parfois.
                bande = max(2, int(min(rgba.shape[:2]) * 0.07))
                rgba[:bande, :, 3] = rgba[-bande:, :, 3] = 0
                rgba[:, :bande, 3] = rgba[:, -bande:, 3] = 0
            objet = recadrer(Image.fromarray(rgba, "RGBA"), taille)
            objet.save(CIBLE / dossier / f"{nom}.webp", "WEBP", quality=88, method=6)
        print(f"{planche} : {len(noms)} objets → assets/images/{dossier}/")

    (CIBLE / "fonds").mkdir(parents=True, exist_ok=True)
    for source, nom in FONDS.items():
        Image.open(SOURCE / f"{source}.png").convert("RGB").save(CIBLE / "fonds" / f"{nom}.webp", "WEBP", quality=80, method=6)
    print("fonds : 2 images → assets/images/fonds/")

    (CIBLE / "logo").mkdir(parents=True, exist_ok=True)
    Image.open(SOURCE / "arene-icone-app.png").convert("RGB").resize((1024, 1024), Image.LANCZOS).save(CIBLE / "logo" / "icone-app.png")
    print("icône de l'application : assets/images/logo/icone-app.png (1024 × 1024)")


if __name__ == "__main__":
    main()
