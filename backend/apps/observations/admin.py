from django.contrib import admin

from .models import Observation, Species

admin.site.register(Species)
admin.site.register(Observation)
