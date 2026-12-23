# Dan Buxton's documentation site

Practical notes on software development, research and the homelab. Built with Jekyll and [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy), adapted from [Techno Tim's documentation site](https://github.com/timothystewart6/techno-tim.github.io). The searchable Documentation archive retains the inherited tutorials with Techno Tim credited and a direct link to each original article.

## Upstream documentation links

Change `documentation_source_url` in `_config.yml` if the original documentation moves to another domain or base path. Rebuild the site and the archive index, individual guide links and About page will use the new address. Links use the original `/posts/<slug>/` paths; if upstream also changes those paths, the individual mappings will need revisiting. The separate image CDN configuration stays unchanged.

## Adding personal posts

Place new articles in `_posts/dan-buxton/`, using the Jekyll filename format `YYYY-MM-DD-post-title.md`. They will inherit Dan Buxton as the author, appear in Notes, search and the personal RSS feed. Keep inherited documentation directly in `_posts/` at the original upstream filenames.

## Updating the inherited guides

The upstream Markdown files stay directly in `_posts/`, unchanged, so updates can be imported without moving or rewriting them. New root-level guides automatically inherit Techno Tim's author credit, archive status and original image CDN. The `_posts/dan-buxton/` override keeps personal articles separate, including their own image paths.

For a guide-only update, fetch [the original repository](https://github.com/timothystewart6/techno-tim.github.io), start a review branch, and restore only the root-level Markdown files from the desired upstream commit (for example, `git restore --source=<upstream-commit> -- ':(glob)_posts/*.md'`). Review the additions, changes and removals before committing, and check the build and original source links. This leaves personal posts and site configuration untouched. Use a pull request rather than directly updating the publishing branch.

## Preview locally

With Ruby 3.3 and Bundler installed:

```sh
bundle install
bundle exec jekyll serve --config _config.yml,_config.local.yml
```

Open <http://localhost:4000/dan-buxton.github.io/>. Previewing locally does not deploy the site. Pushing changes to `master` can trigger the existing GitHub Pages deployment workflow.
