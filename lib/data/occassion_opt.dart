class OccasionOptions {
  static const Map<String, List<String>> groups = {
    'Education': [
      'School',
      'College',
      'University',
      'Coaching Class',
      'Graduation',
    ],
    'Work': [
      'Office',
      'Work From Home',
      'Interview',
      'Business Meeting',
      'Conference',
      'Client Meeting',
    ],
    'Casual': [
      'Daily Outing',
      'Shopping',
      'Brunch',
      'Cafe Visit',
      'Movie',
      'Friends Meetup',
    ],
    'Social': [
      'Birthday',
      'Anniversary',
      'Date',
      'House Party',
      'Dinner Party',
    ],
    'Wedding': [
      'Engagement',
      'Wedding',
      'Reception',
      'Sangeet',
      'Mehendi',
      'Haldi',
    ],
    'Formal': [
      'Formal Event',
      'Award Ceremony',
      'Networking Event',
      'Presentation',
    ],
    'Festive': [
      'Festival',
      'Religious Celebration',
      'Family Function',
    ],
    'Travel': [
      'Vacation',
      'Road Trip',
      'Beach Trip',
      'Sightseeing',
    ],
    'Fitness': [
      'Gym',
      'Yoga',
      'Sports',
      'Outdoor Activity',
    ],
  };

  static List<String> get all =>
      groups.values.expand((items) => items).toList();

  static String? groupFor(String event) {
    for (final entry in groups.entries) {
      if (entry.value.any(
        (item) => item.toLowerCase() == event.trim().toLowerCase(),
      )) {
        return entry.key;
      }
    }
    return null;
  }

  static List<String> relatedTo(String event) {
    final group = groupFor(event);
    if (group == null) return [];
    return groups[group] ?? [];
  }
}