"""
Create the missing chat room for meetings that predate rooms.

Rooms are created by the post_save signal on Meeting, so meetings created
before that signal existed have none, and their detail and list views
raise Meeting.room.RelatedObjectDoesNotExist (HTTP 500).
"""

from django.db import migrations


def create_missing_rooms(apps, schema_editor):
    """Create a room for every meeting that does not have one."""
    Meeting = apps.get_model("core", "Meeting")
    Room = apps.get_model("core", "Room")

    meetings_without_room = Meeting.objects.filter(room__isnull=True)
    Room.objects.bulk_create(
        [Room(meeting=meeting) for meeting in meetings_without_room]
    )


class Migration(migrations.Migration):

    dependencies = [
        ("core", "0019_roomreadstate"),
    ]

    operations = [
        # Reversing must not delete rooms: they may hold chat history.
        migrations.RunPython(create_missing_rooms, migrations.RunPython.noop),
    ]
