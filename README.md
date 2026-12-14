# Dan Buxton's documentation site

Practical notes on software development, research and the homelab. Built with Jekyll and [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy), adapted from [Techno Tim's documentation site](https://github.com/timothystewart6/techno-tim.github.io). Inherited tutorials remain in the source repository for reference but are excluded from the personal website. See [Techno Tim's original site](https://docs.technotim.com/) for those articles.

## Preview locally

With Ruby 3.3 and Bundler installed:

```sh
bundle install
bundle exec jekyll serve --config _config.yml,_config.local.yml
```

Open <http://localhost:4000/dan-buxton.github.io/>. Previewing locally does not deploy the site. Pushing changes to `master` can trigger the existing GitHub Pages deployment workflow.
