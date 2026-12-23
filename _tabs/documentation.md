---
title: Documentation
icon: fas fa-book-open
order: 4
---

This archive contains guides originally written by **Techno Tim (Timothy Stewart)**. Use the site search to find a topic, or browse by year below. For updates, check [Techno Tim’s original documentation]({% include original-documentation-url.html path="/" %}). [Dan’s own write-ups]({{ '/notes/' | relative_url }}) are listed separately.

{% assign archive = site.posts | where: 'documentation_archive', true | group_by_exp: 'post', "post.date | date: '%Y'" %}
{% for year in archive %}
<h2 id="guides-{{ year.name }}">{{ year.name }}</h2>
<ul>
  {% for post in year.items %}
  {% capture original_guide %}{% include original-documentation-url.html path=post.url %}{% endcapture %}
  <li><a data-archived-guide href="{{ post.url | relative_url }}">{{ post.title | escape }}</a> · <a data-original-guide href="{{ original_guide | escape }}" aria-label="Original: {{ post.title | escape }}">Original</a></li>
  {% endfor %}
</ul>
{% endfor %}
