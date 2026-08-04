import uuid

from django.conf import settings
from django.db import models


class Species(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    scientific_name = models.CharField(max_length=200, unique=True)
    common_name = models.CharField(max_length=200)
    conservation_status = models.CharField(max_length=50, blank=True)

    class Meta:
        verbose_name_plural = "species"
        ordering = ["common_name"]

    def __str__(self):
        return self.common_name


class Observation(models.Model):
    """
    Une observation créée côté app (inférence on-device), synchronisée ici.
    individual_count vient du comptage par tracking, confidence_score du
    modèle de classification embarqué — le backend ne recalcule rien,
    il persiste le résultat déjà produit sur l'appareil.
    """

    class MediaType(models.TextChoices):
        PHOTO = "photo", "Photo"
        VIDEO = "video", "Vidéo"
        AUDIO = "audio", "Audio (chant)"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="observations"
    )
    species = models.ForeignKey(
        Species, on_delete=models.SET_NULL, null=True, blank=True, related_name="observations"
    )
    latitude = models.FloatField()
    longitude = models.FloatField()
    captured_at = models.DateTimeField()
    individual_count = models.PositiveIntegerField(default=1)
    confidence_score = models.FloatField(null=True, blank=True)
    media_type = models.CharField(max_length=10, choices=MediaType.choices)
    media_file = models.FileField(upload_to="observations/%Y/%m/", null=True, blank=True)
    synced_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-captured_at"]
        indexes = [models.Index(fields=["captured_at"]), models.Index(fields=["species"])]

    def __str__(self):
        return f"{self.species or 'espèce inconnue'} — {self.captured_at:%Y-%m-%d}"
