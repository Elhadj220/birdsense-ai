from rest_framework import serializers

from .models import Observation, Species


class SpeciesSerializer(serializers.ModelSerializer):
    class Meta:
        model = Species
        fields = ["id", "scientific_name", "common_name", "conservation_status"]


class ObservationSerializer(serializers.ModelSerializer):
    species_name = serializers.CharField(source="species.common_name", read_only=True, default=None)
    latitude = serializers.FloatField(min_value=-90, max_value=90)
    longitude = serializers.FloatField(min_value=-180, max_value=180)
    individual_count = serializers.IntegerField(min_value=1, default=1)
    confidence_score = serializers.FloatField(
        min_value=0, max_value=1, required=False, allow_null=True
    )

    class Meta:
        model = Observation
        fields = [
            "id", "user", "species", "species_name", "latitude", "longitude",
            "captured_at", "individual_count", "confidence_score", "media_type",
            "media_file", "synced_at",
        ]
        read_only_fields = ["id", "user", "synced_at"]

    def create(self, validated_data):
        validated_data["user"] = self.context["request"].user
        return super().create(validated_data)
