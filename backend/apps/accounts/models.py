import uuid

from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    """
    Utilisateur de l'application. Le champ role distingue les usages
    (grand public vs scientifique) sans dupliquer l'app comme prévu
    dans les spécifications d'écrans (bascule d'affichage, pas deux apps).
    """

    class Role(models.TextChoices):
        PUBLIC = "public", "Grand public"
        SCIENTIFIC = "scientific", "Scientifique"
        RANGER = "ranger", "Agent de terrain"

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.PUBLIC)

    def __str__(self):
        return self.email or self.username
