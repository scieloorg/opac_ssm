# -*- coding: utf-8 -*-
from __future__ import unicode_literals

from django.conf import settings
from django.urls import re_path

from . import views

urlpatterns = [

    re_path(r'^upload/$', views.upload, name='upload'),

]
