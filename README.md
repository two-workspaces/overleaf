# Deploy and Host Overleaf on Railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/overleaf-server?referralCode=sLjDXb&utm_medium=integration&utm_source=button&utm_campaign=overleaf)

[Overleaf](https://github.com/overleaf/overleaf) is the open-source collaborative LaTeX editor: write papers, theses, reports and books in the browser, with real-time co-editing, a live PDF preview, project history and a rich text mode. This template runs Overleaf Community Edition (the official image, pinned) with its own MongoDB and Redis, a TeX Live that compiles most documents out of the box, and an administrator account created for you on the first boot.

## About Hosting Overleaf

- **Yours from the first second.** The first administrator is created from `OVERLEAF_ADMIN_EMAIL` and the generated `OVERLEAF_ADMIN_PASSWORD` before the web server starts. The `/launchpad` page, where the first visitor of a fresh Overleaf could make themselves administrator, is closed. There is no public sign-up: the administrator adds users.
- **Three services.** Overleaf (its web, real-time, compile and history services and nginx, in one container), MongoDB as a single-node replica set, and Redis. Projects, uploaded files and history are kept on Railway volumes, so they survive redeploys and upgrades.
- **LaTeX packages included.** Upstream's image ships TeX Live's basic scheme only. This template adds the recommended and extra LaTeX collections, fonts, maths and science, TikZ/PGF pictures, and BibLaTeX with Biber. Set `TEXLIVE_PACKAGES=scheme-full` for everything.
- **A clear page instead of a crash loop.** If a secret or the admin login is missing, the volume isn't attached, or the service has less than 1.5 GB of memory, the service shows a page that says what to fix and starts nothing.

## Common Use Cases

- A private LaTeX editor for a research group, lab or department, with projects kept on infrastructure you control
- Thesis and paper writing with co-authors editing the same document live
- Course material, exam papers and handouts written by a teaching team
- Company reports, technical documentation and books typeset in LaTeX

## Dependencies for Overleaf Hosting

- MongoDB (included, as a single-node replica set)
- Redis (included)

### Deployment Dependencies

- [Overleaf on GitHub](https://github.com/overleaf/overleaf)
- [Overleaf Community Edition documentation](https://docs.overleaf.com/on-premises)
- [Template source on GitHub](https://github.com/two-workspaces/overleaf)

### Implementation Details

**Sign in.** Wait for the first deploy to finish (the first boot sets up the database, a few minutes), open the Overleaf service's domain, and log in with `OVERLEAF_ADMIN_EMAIL` and `OVERLEAF_ADMIN_PASSWORD` from the service's **Variables** tab. Change the password under **Account settings**: editing the variable later has no effect.

**Add users.** As the administrator, open **Admin > Manage Users** and register each person's email. Overleaf shows a link for them to set a password. Send it to them yourself unless email is set up.

**Email (optional).** Set `OVERLEAF_EMAIL_FROM_ADDRESS`, `OVERLEAF_EMAIL_SMTP_HOST`, `OVERLEAF_EMAIL_SMTP_PORT`, `OVERLEAF_EMAIL_SMTP_USER` and `OVERLEAF_EMAIL_SMTP_PASS` (upstream's variable names). Railway opens outbound SMTP on the Pro plan only. On other plans, Overleaf can send through Amazon SES (`OVERLEAF_EMAIL_DRIVER=ses` with the `OVERLEAF_EMAIL_AWS_SES_*` variables).

**Custom domain.** Add it to the Overleaf service, set `OVERLEAF_SITE_URL` to `https://your.domain`, and redeploy.

**More LaTeX packages.** Set `TEXLIVE_PACKAGES` to a list of TeX Live package or collection names (for example `collection-latexrecommended collection-latexextra collection-langeuropean`), or `scheme-full` for everything, and redeploy: they are installed when the image is built. Packages installed in a running container are lost at the next redeploy.

**Resources.** Overleaf runs about a dozen Node.js services in one container. Measured on Railway: about 1.2 GB of memory in use at rest and around 1.3 GB while compiling, plus about 0.3 GB for MongoDB and a few MB for Redis. Give the Overleaf service 2 GB, which needs the Hobby plan or above. Below 1.5 GB (the Free and Trial plans) it can't start, and the service shows a page saying so instead of restarting in a loop.

Notes and limits:

- Community Edition compiles every project in the same container, without the sandboxed compiles of Server Pro. Only add users you trust.
- Back up the MongoDB and Overleaf volumes before upgrades: Railway volumes aren't a portable backup.
- Each template update pins a newer Overleaf release. Database migrations run on the next boot.
- Overleaf is AGPL-3.0. This template's wrapper files are MIT. Overleaf is a trademark of Digital Science UK Ltd; this template is not affiliated with Overleaf.

## Why Deploy Overleaf on Railway?

Railway is a singular platform to deploy your infrastructure stack. Railway will host your infrastructure so you don't have to deal with configuration, while allowing you to vertically and horizontally scale it.

By deploying Overleaf on Railway, you are one step closer to supporting a complete full-stack application with minimal burden. Host your servers, databases, AI agents, and more on Railway.
