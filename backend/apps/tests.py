from django.contrib.auth import get_user_model
from django.core.cache import cache
from rest_framework.test import APITestCase

from apps.observations.models import Observation, Species

User = get_user_model()
API = "/api/v1"
VALID = {"latitude": 14.7, "longitude": -17.4, "captured_at": "2026-08-01T08:00:00Z",
         "media_type": "photo", "confidence_score": 0.9}


class AuthTests(APITestCase):
    def setUp(self):
        cache.clear()

    def test_register_login_and_refresh(self):
        account = {"username": "awa", "email": "awa@example.com", "password": "Baobab-Teranga-42"}
        response = self.client.post(f"{API}/auth/register/", account)
        self.assertEqual(response.status_code, 201)
        self.assertNotIn("password", response.data)
        tokens = self.client.post(f"{API}/auth/login/", account).data
        refreshed = self.client.post(f"{API}/auth/refresh/", {"refresh": tokens["refresh"]})
        self.assertIn("refresh", refreshed.data)
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {refreshed.data['access']}")
        self.assertEqual(self.client.get(f"{API}/auth/me/").data["username"], "awa")

    def test_role_cannot_be_chosen_at_registration(self):
        self.client.post(f"{API}/auth/register/", {
            "username": "awa", "password": "Baobab-Teranga-42", "role": "ranger"})
        self.assertEqual(User.objects.get().role, User.Role.PUBLIC)

    def test_weak_password_rejected(self):
        response = self.client.post(f"{API}/auth/register/", {"username": "awa", "password": "password"})
        self.assertEqual(response.status_code, 400)


class ObservationTests(APITestCase):
    def setUp(self):
        cache.clear()
        self.alice = User.objects.create_user("alice", password="x")
        self.bob = User.objects.create_user("bob", password="x")
        self.client.force_authenticate(self.alice)

    def test_authentication_required(self):
        self.client.force_authenticate(None)
        self.assertEqual(self.client.get(f"{API}/observations/").status_code, 401)

    def test_owner_is_the_connected_user(self):
        response = self.client.post(f"{API}/observations/", {**VALID, "user": str(self.bob.id)})
        self.assertEqual(response.status_code, 201)
        self.assertEqual(Observation.objects.get().user, self.alice)

    def test_other_users_observations_are_hidden(self):
        created = self.client.post(f"{API}/observations/", VALID).data
        self.client.force_authenticate(self.bob)
        self.assertEqual(self.client.get(f"{API}/observations/").data["count"], 0)
        self.assertEqual(self.client.delete(f"{API}/observations/{created['id']}/").status_code, 404)

    def test_invalid_values_rejected(self):
        for field, value in (("latitude", 91), ("longitude", -181), ("confidence_score", 1.5),
                             ("individual_count", 0), ("media_type", "texte")):
            with self.subTest(field=field):
                response = self.client.post(f"{API}/observations/", {**VALID, field: value})
                self.assertEqual(response.status_code, 400)
                self.assertIn(field, response.data)

    def test_summary_counts_each_known_species_once(self):
        heron = Species.objects.create(scientific_name="Ardea cinerea", common_name="Héron cendré")
        for day, species in ((1, heron), (2, heron), (3, None)):
            Observation.objects.create(
                user=self.alice, species=species, latitude=0, longitude=0, individual_count=2,
                captured_at=f"2026-08-0{day}T08:00:00Z", media_type="photo")
        self.assertEqual(self.client.get(f"{API}/observations/summary/").data, {
            "total_observations": 3, "distinct_species": 1, "total_individuals": 6})

    def test_openapi_schema(self):
        self.assertEqual(self.client.get("/api/schema/").status_code, 200)
