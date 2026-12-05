# Is GitHub right for me?

This template is built for GitHub. Before you commit to it, read this comparison of
**GitHub**, **GitLab**, **Forgejo** and **Codeberg** for making a Godot game, alone and in a team.

Back to the [docs index](../README.md).

> **Prices and limits change.** Everything below was read from the providers' own pages on
> **2026-12-05**; the sources are listed at the end. Check the current pages before you pay or
> depend on a limit. Amounts are in US dollars.

## The short answer

- **You want this template to work as it is:** use GitHub. The workflow is GitHub Actions.
- **Your game's source is open, and you do not want to pay:** a public GitHub repository is free
  and has every feature. [Codeberg](https://codeberg.org) is the non-profit alternative.
- **Your game is closed source:** GitHub, GitLab or your own server all work. Which is cheapest depends
  on the team size: see [A team](#a-team).
- **A team that can pay a little:** GitHub Team costs about 4 dollars per person per month and unlocks
  the protection features this template relies on in private repositories.
- **You choose another host:** start from a [ready-made template for it](other-hosts.md#ready-made-templates-for-the-other-hosts).

```mermaid
flowchart TD
    start(["Where should the game live?"]):::step --> open{"Is the source open,<br/>with a free licence?"}:::gate
    open -- "yes" --> pref{"Do you prefer a non-profit host<br/>and can run your own CI runner?"}:::gate
    pref -- "yes" --> cb["Codeberg<br/>(Forgejo)"]:::build
    pref -- "no" --> ghpub["GitHub, public repository<br/>everything is free"]:::publish
    open -- "no" --> own{"Will someone run<br/>a server for you?"}:::gate
    own -- "yes" --> fj["Your own Forgejo<br/>or GitLab Self-Managed"]:::build
    own -- "no" --> team{"More than one person?"}:::gate
    team -- "no" --> solo["GitHub Free, private<br/>or GitLab Free"]:::publish
    team -- "yes" --> paid{"Can you pay about<br/>4 dollars per person per month?"}:::gate
    paid -- "yes" --> ghteam["GitHub Team"]:::publish
    paid -- "no" --> gl["GitLab Free<br/>(up to 5 people)<br/>or your own server"]:::build
    classDef step fill:#cfe2ff,stroke:#2f6fdc,color:#0b2447
    classDef build fill:#ffe8a3,stroke:#c28a00,color:#3d2c00
    classDef publish fill:#c9f0d3,stroke:#2e9e57,color:#0b3320
    classDef gate fill:#e3d7ff,stroke:#7a56d6,color:#24104f
```

Green boxes work with this template as it is. Amber boxes need the workflow ported or a server run by you.

## The four, in one table

| | GitHub | GitLab (gitlab.com) | Forgejo | Codeberg |
| --- | --- | --- | --- | --- |
| **What it is** | Hosted service by Microsoft | Hosted service by GitLab (also self-managed) | Free software you run yourself | A hosted Forgejo, run by a non-profit association |
| **Cost to start** | Free | Free | Free software, but you pay for a server and your own time | Free, paid by donations and membership fees |
| **Private repositories** | Unlimited, with fewer features on Free | Yes, but Free is limited to 5 users per group | Yes, it is your server | Only a small allowance (see below) |
| **Built-in CI** | GitHub Actions | GitLab CI/CD | Forgejo Actions (similar to GitHub Actions) | Woodpecker (by request) and Forgejo Actions on your own runner |
| **Free CI amount, private repo** | 2,000 Linux minutes a month on Free | 400 minutes a month per group on Free | Your own runner, no limit but your hardware | Woodpecker by request, or your own runner |
| **Works with this template** | Yes | Needs a rewrite of the workflow | Needs changes: see [Using the template elsewhere](other-hosts.md#using-the-template-elsewhere) | Needs the same changes |
| **Best for** | Most people, and the largest community | Teams that want one tool for code, CI and planning | People who want control or independence | Open-source projects that share the non-profit's goals |

## What a Godot game needs from a host

Use this list to compare any host, not just these four.

1. **Git hosting with pull or merge requests**, so changes are reviewed and built before they are merged.
2. **CI that can run a container**, because the build uses a 2.6 GB image with Godot inside.
3. **Secrets that pull requests cannot read**, for the itch.io key and the Android signing key.
4. **Large files.** Art and audio are big. Check the Git LFS or repository size limit: see
   [Large files](#large-files).
5. **Rules for `main`**, such as required reviews and required checks, if more than one person merges.
6. **Releases with downloads**: a tag and a page with the builds.
7. **Enough free CI time** for several exports per pull request. A run of this template exports four
   platforms and pulls a large image. An empty sample project typically takes about 2 to 4 minutes for a pull request, and a real game takes longer. See
   [How it works](../guides/how-it-works.md) for what each job does.

## As a solo developer

You do not need review rules, so the free plans are usually enough. What matters is whether your
repository is **public** and how much CI time you get.

### GitHub

- **Public repository:** every feature is free, including environments, and standard-runner minutes
  are free. This is the best choice for an open-source game.
- **Private repository on Free:** unlimited private repositories and 2,000 included Linux
  minutes a month (the docs list the included usage as 12 dollars, and a standard Linux minute costs 0.006 dollars). At a few
  minutes a run for a small game, that is hundreds of runs a month, but a game with large assets uses more. Git LFS has 10 GiB of storage and 10 GiB of
  downloads a month.
- **The catch for this template:** GitHub's documentation says environments, environment secrets and
  deployment branch limits in **private** repositories need GitHub Pro, Team or Enterprise. Branch
  protection, rulesets and required reviewers also need a paid plan in private repositories. Plans change, so check on your own account and see
  [GitHub settings](../guides/settings.md#plans-and-private-repositories). If the
  environment is not available, use normal repository secrets and remove the `environment: release` lines.

### GitLab

- Free gives 400 compute minutes a month per group and 10 GiB per project for the repository and LFS
  together. That is far fewer builds than GitHub Free gives, at the same size of build.
- The Free plan allows 5 users in a private top-level group, which is enough for you.
- You must rewrite the workflow, because this template uses GitHub Actions. The template this one
  started from is a GitLab one: [geekwagon/godot-template](https://gitlab.com/geekwagon/shared/godot-template).

### Forgejo (your own)

- It costs a server, which can be small, and your time to install, update and back it up. You also run
  your own CI runner. You get full control and no limits except your hardware.
- It is a good fit if you already have a home server and like to own your tools. It is more work than a
  hosted service, and nobody else fixes it when it breaks.
- Forgejo Actions looks like GitHub Actions, but the template needs changes to run on it.

### Codeberg

- A non-profit association (Codeberg e.V.). It is for **free and open-source software**. Its documentation
  says that it does not offer private hosting for commercial projects, and allows only about 100 MB of
  private content for contributors to free software.
- So it is a good home for an **open-source game**, and the wrong place for a closed-source commercial
  one. If your source is open but you sell the game, ask Codeberg whether that fits its rules.
- CI: its documentation describes Woodpecker CI (access by request, limited role-based access control,
  linux/amd64 only) and Forgejo Actions on your own runner. A Godot export that pulls a 2.6 GB image is
  a heavy job for shared infrastructure, so plan on your own runner.

## A team

A team changes the cost and the features you need. The main differences are in
**private** repositories, where a commercial team usually works.

### What you get without paying, and what needs a paid plan

| Feature, in a private repository | GitHub Free | GitHub Team | GitLab Free | GitLab Premium |
| --- | --- | --- | --- | --- |
| Number of people | Unlimited | Unlimited | **5 per group** | Unlimited |
| Required reviews, protected branches, code owners | **No** | Yes | See GitLab's plan comparison | See GitLab's plan comparison |
| Rulesets for `main` | **No** | Yes | | |
| Environments and environment secrets | No (GitHub's docs; check your plan) | Yes | | |
| Required reviewers on an environment | No | **No** (Enterprise only) | | |
| Included CI usage | 2,000 Linux minutes a month | 3,000 Linux minutes a month | 400 minutes a month per group | 10,000 minutes a month per group |
| Git LFS or repository storage | 10 GiB storage, 10 GiB downloads | 250 GiB storage, 250 GiB downloads | 10 GiB per project (repository plus LFS) | 500 GiB per project |

The GitHub rows come from GitHub's plan and environment documentation. For GitLab, the plan comparison
page lists features such as protected environments and multiple approvers. It does not state in the
text of the page which plan includes each, so look at the live page for those before you decide.

For this template, this means:

- **A team on GitHub Free** can use the build and the release, but cannot protect `main` or make it require
  reviews. Anyone with write access could push a change to `main` directly, and the release environment's
  `main`-only limit then no longer protects the secrets.
- **GitHub Team** fixes that for about 4 dollars per person per month. That is the cheapest route to a
  protected `main` with this template.
- **Required reviewers on the release environment** in a private repository need GitHub Enterprise
  (about 21 dollars per person per month). Without it you can still protect releases by turning on
  `AUTO_PUBLISH=false` and letting only a release manager press **Run workflow**. See
  [Releasing](../guides/team.md#releasing).

### What it costs per month

Prices are per user per month. GitLab Premium is billed annually. Totals are rounded and exclude tax
and any extra CI minutes or storage you buy.

| Team size | GitHub Free | GitHub Team | GitLab Free | GitLab Premium | Forgejo (own server) | Codeberg |
| --- | --- | --- | --- | --- | --- | --- |
| 3 | 0 | about 12 | 0 | about 87 | server and your time | 0, open source only |
| 5 | 0 | about 20 | 0 | about 145 | server and your time | 0, open source only |
| 10 | 0 | about 40 | Over the 5-user limit | about 290 | server and your time | 0, open source only |

Things the table hides:

- **Extra CI time** costs money on both services. GitHub bills extra Linux minutes at 0.006 dollars a minute.
  GitLab sells extra compute minutes at 10 dollars per 1,000, one time.
- **GitLab Free is capped at 5 people** per private top-level group.
- **Qualifying open-source projects, schools and start-ups** can get GitLab Ultimate free through
  GitLab's community programs.
- **Self-hosting is cheap in money and not in time.** A small server may cost a few dollars a month, but
  somebody has to update it, back it up, secure it and fix it. Count that person's time.
- **Larger CI runners and your own runners** change the CI numbers. Self-hosted runners are free on
  GitHub too, so a team can keep GitHub and run its own build machine.

### Which is better for a team

- **Choose GitHub Team** if you want this template as it is, and the cost is small compared with
  what the team earns or spends on art, audio and tools.
- **Choose GitLab Premium** if the team already uses GitLab, or wants issue planning, CI and
  security tools in one product, and accepts the price. You will need the GitLab version of the
  workflow.
- **Choose your own Forgejo or GitLab Self-Managed** if the team needs the code on its own network, has
  someone who can run a server, and values not paying per seat.
- **Choose a public GitHub repository or Codeberg** if the project is open source. A big team of
  volunteers pays nothing.
- **A large studio** with single sign-on, audit logs and approvals on private releases is the case for
  GitHub Enterprise or GitLab Ultimate. Ask the provider about pricing.

## Large files

Games have big binary files, so check this before you choose.

| Host | Included for large files |
| --- | --- |
| GitHub Free | Git LFS: 10 GiB storage, 10 GiB downloads a month. Over the limit, without a payment method, you can still clone but not push, and LFS downloads stop until the next month. |
| GitHub Team | Git LFS: 250 GiB storage, 250 GiB downloads a month. |
| GitLab Free | 10 GiB per project, repository and LFS together. Premium: 500 GiB per project. |
| Codeberg | No fixed quota for valid projects, but ask first if you will use more than 750 MiB of Git storage or 1.5 GiB of packages, LFS and attachments. |
| Your own Forgejo | Your disk. |

Every run of this template that checks out Git LFS files downloads them again and counts against the
download limit: see [Caveats and risks](../guides/risks.md).

## Other things that tip the choice

- **Where other Godot developers are.** The Godot engine and many community plugins live on
  GitHub, so it is easiest to find help, open an issue or send a pull request to a plugin there.
- **Hosting the web build.** All of them offer static site hosting, but this template uploads the web
  build to itch.io, which hosts it for you. Host it yourself only if you want your own address.
- **Where your data sits and who owns the host.** GitHub belongs to Microsoft. GitLab.com is run by
  GitLab. Codeberg is run by a non-profit association. Forgejo can sit wherever you put the server.
  Check the terms if your team has rules about this.
- **AI and data use.** Providers have different terms for how they use hosted code. Read them if
  that matters to your team.
- **Support.** GitHub and GitLab offer paid support on the paid plans. Codeberg and Forgejo are
  community-supported.

## Sources

Read on 2026-12-05. They change, so follow the links before you decide.

- GitHub: [plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans),
  [pricing](https://github.com/pricing),
  [environments](https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-deployments/managing-environments-for-deployment),
  [rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets),
  [billing for Actions](https://docs.github.com/en/billing/managing-billing-for-your-products/managing-billing-for-github-actions/about-billing-for-github-actions)
  and [billing for Git LFS](https://docs.github.com/en/billing/managing-billing-for-your-products/managing-billing-for-git-large-file-storage/about-billing-for-git-large-file-storage).
- GitLab: [pricing](https://about.gitlab.com/pricing/) and
  [feature comparison](https://about.gitlab.com/pricing/feature-comparison/).
- Forgejo: [the project](https://forgejo.org/) and its
  [Actions reference](https://forgejo.org/docs/latest/user/actions/reference/).
- Codeberg: the [FAQ](https://docs.codeberg.org/getting-started/faq/) and the
  [CI documentation](https://docs.codeberg.org/ci/).
- Templates: the repository pages linked in [Ready-made templates for the other hosts](other-hosts.md#ready-made-templates-for-the-other-hosts),
  and the GitHub, GitLab and Codeberg or Forgejo APIs for their last activity, licence and archived status.
