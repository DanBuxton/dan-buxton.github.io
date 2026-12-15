---
searchable: true
layout: page
title: Check that a recording contains data, not just markers
permalink: /notes/check-the-recording/
date: 2026-12-14 00:00:00 +0000
description: A quick dry-run check for recordings that combine signals and event logs.
author: dan_buxton
include_in_feed: true
---

By [Dan Buxton]({{ '/about/' | relative_url }}).

When recording data from several sources, seeing all the expected streams listed is a good start. It doesn't tell you whether those streams actually wrote samples to disk.

For a dry run, I'd stop the recorder and open the saved file, then check it in this order:

1. Find the start and end markers for each part of the session you expect to analyse.
2. For each required stream, confirm that samples are present throughout the relevant window. If the session includes a baseline and a task, check both separately.
3. Report missing optional streams and any obvious gaps instead of reducing the result to a single green tick.

A simple test of the checker is to give it a file with valid markers but empty signal streams. That file should fail. Checking the saved file is the part that matters: it tests what you'll actually have when you sit down to analyse the session.
