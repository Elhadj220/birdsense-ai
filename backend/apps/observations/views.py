from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from .models import Observation, Species
from .serializers import ObservationSerializer, SpeciesSerializer


class SpeciesViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Species.objects.all()
    serializer_class = SpeciesSerializer
    permission_classes = [IsAuthenticated]


class ObservationViewSet(viewsets.ModelViewSet):
    serializer_class = ObservationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        # Chaque utilisateur ne voit que ses propres observations pour l'instant ;
        # une vue "communauté" pourra être ajoutée en Should Have.
        return Observation.objects.filter(user=self.request.user).select_related("species")

    @action(detail=False, methods=["get"])
    def summary(self, request):
        qs = self.get_queryset()
        return Response({
            "total_observations": qs.count(),
            "distinct_species": qs.values("species").distinct().count(),
        })
