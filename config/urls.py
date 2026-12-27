# -*- coding: utf-8 -*-
from __future__ import unicode_literals

from django.conf import settings
from django.urls import include, re_path
from django.conf.urls.static import static
from django.contrib import admin
from django.views.generic import TemplateView
from django.views import defaults as default_views
from tastypie.api import Api
from tastypie.utils import trailing_slash
from assets_manager.views import home
from assets_manager.api.resources import (
    AssetResource,
    AssetBucketResource,
)


# api
v1_api = Api(api_name='v1')
v1_api.register(AssetResource())
v1_api.register(AssetBucketResource())


urlpatterns = [
    re_path(r'^$', home, name='home'),
    re_path(r'^about/$', TemplateView.as_view(template_name='pages/about.html'), name='about'),

    # Django Admin, use {% url 'admin:index' %}
    re_path(settings.ADMIN_URL, admin.site.urls),

    # User management
    re_path(r'^users/', include('opac_ssm.users.urls', namespace='users')),
    re_path(r'^accounts/', include('allauth.urls')),

    # Your stuff: custom urls includes go here
    re_path(r'^search/', include('haystack.urls')),

    # Assets Manager
    re_path(r'^assets/', include('assets_manager.urls')),

    # API
    re_path(r'^api/', include(v1_api.urls)),

] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)


if settings.DEBUG:
    # This allows the error pages to be debugged during development, just visit
    # these url in browser to see how these error pages look like.
    urlpatterns += [
        re_path(r'^400/$', default_views.bad_request, kwargs={'exception': Exception('Bad Request!')}),
        re_path(r'^403/$', default_views.permission_denied, kwargs={'exception': Exception('Permission Denied')}),
        re_path(r'^404/$', default_views.page_not_found, kwargs={'exception': Exception('Page not Found')}),
        re_path(r'^500/$', default_views.server_error),
    ]

    if 'debug_toolbar' in settings.INSTALLED_APPS:
        import debug_toolbar

        urlpatterns += [
            re_path(r'^__debug__/', include(debug_toolbar.urls)),
        ]
