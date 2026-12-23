---
searchable: true
title: Notes
icon: fas fa-book
order: 3
---

My own technical write-ups, separate from the archived documentation.

{% assign personal_posts = site.posts | where: "author", "dan_buxton" %}
{% for post in personal_posts %}
- <a data-personal-post href="{{ post.url | relative_url }}">{{ post.title | escape }}</a> · {{ post.date | date: "%d %B %Y" }}
{% endfor %}

## Research notes

- [Check that a recording contains data, not just markers]({{ '/notes/check-the-recording/' | relative_url }}) · Research software
