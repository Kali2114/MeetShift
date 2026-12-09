"""
Tests for data migrations.
"""

from importlib import import_module

from core.models import Room
from core.tests import utils
from django.apps import apps
from django.test import TestCase

backfill = import_module("core.migrations.0020_backfill_meeting_rooms")


class BackfillMeetingRoomsTests(TestCase):
    """Test the migration that creates rooms for meetings without one."""

    def setUp(self):
        self.organizer = utils.create_user()

    def test_creates_room_for_meeting_without_one(self):
        """A meeting that lost its room gets a new one."""
        meeting = utils.create_meeting(organizer=self.organizer)
        Room.objects.filter(meeting=meeting).delete()

        backfill.create_missing_rooms(apps, None)

        self.assertTrue(Room.objects.filter(meeting=meeting).exists())

    def test_keeps_existing_rooms(self):
        """Meetings that already have a room keep it and get no second one."""
        meeting = utils.create_meeting(organizer=self.organizer)
        room = meeting.room

        backfill.create_missing_rooms(apps, None)

        self.assertEqual(Room.objects.filter(meeting=meeting).count(), 1)
        self.assertEqual(Room.objects.get(meeting=meeting).pk, room.pk)
