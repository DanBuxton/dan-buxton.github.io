# Dan Buxton's documentation site

Practical notes on software development, research and the homelab. Built with Jekyll and [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy), adapted from [Techno Tim's documentation site](https://github.com/timothystewart6/techno-tim.github.io). The searchable Documentation archive retains the inherited tutorials with Techno Tim credited and a direct link to each original article.

## Upstream documentation links

Change `documentation_source_url` in `_config.yml` if the original documentation moves to another domain or base path. Rebuild the site and the archive index, individual guide links and About page will use the new address. Links use the original `/posts/<slug>/` paths; if upstream also changes those paths, the individual mappings will need revisiting. The separate image CDN configuration stays unchanged.

## Adding personal posts

Place new articles in `_posts/dan-buxton/`, using the Jekyll filename format `YYYY-MM-DD-post-title.md`. They will inherit Dan Buxton as the author, appear in Notes, search and the personal RSS feed. Keep inherited documentation in `_posts/techno-tim/`.

## Preview locally

With Ruby 3.3 and Bundler installed:

```sh
bundle install
bundle exec jekyll serve --config _config.yml,_config.local.yml
```

Open <http://localhost:4000/dan-buxton.github.io/>. Previewing locally does not deploy the site. Pushing changes to `master` can trigger the existing GitHub Pages deployment workflow.
