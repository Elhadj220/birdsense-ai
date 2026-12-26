from django.db.models import Count, Sum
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
    queryset = Observation.objects.none()  # type utilisé par la documentation OpenAPI
    serializer_class = ObservationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        # Chaque utilisateur ne voit que ses propres observations pour l'instant ;
        # une vue "communauté" pourra être ajoutée en Should Have.
        return Observation.objects.filter(user=self.request.user).select_related("species")

    @action(detail=False, methods=["get"])
    def summary(self, request):
        qs = self.get_queryset()
        # Count(distinct) ignore les espèces inconnues (NULL) et l'ordre par défaut.
        totals = qs.order_by().aggregate(
            total_observations=Count("id"),
            distinct_species=Count("species", distinct=True),
            total_individuals=Sum("individual_count", default=0),
        )
        return Response(totals)
