# -*- coding: utf-8 -*-
from __future__ import absolute_import, unicode_literals

from django.urls import re_path

from . import views

app_name = 'users'

urlpatterns = [
    re_path(
        route=r'^$',
        view=views.UserListView.as_view(),
        name='list'
    ),
    re_path(
        route=r'^~redirect/$',
        view=views.UserRedirectView.as_view(),
        name='redirect'
    ),
    re_path(
        route=r'^(?P<username>[\w.@+-]+)/$',
        view=views.UserDetailView.as_view(),
        name='detail'
    ),
    re_path(
        route=r'^~update/$',
        view=views.UserUpdateView.as_view(),
        name='update'
    ),
]
