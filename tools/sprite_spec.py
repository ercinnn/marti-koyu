"""Çizim ve paketleme betiklerinin paylaştığı ölçüler."""

SIZE = 512  # Blender'dan çıkan kare
FRAME = 256  # oyuna giren kare
VIEW = 2.5  # karenin model birimi olarak yüksekliği
GROUND = 0.12  # ayakların altında kalan boşluk (model birimi)

# ad: (kare sayısı, saniyedeki kare, başa sarar mı)
ANIMATIONS = {
    "idle": (4, 4, True),
    "run": (8, 14, True),
    "jump": (2, 8, False),
    "fall": (2, 8, True),
    "happy": (4, 8, True),
}
