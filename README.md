# NSFW detection action

[![Stand With Ukraine](https://raw.githubusercontent.com/vshymanskyy/StandWithUkraine/main/badges/StandWithUkraine.svg)](https://stand-with-ukraine.pp.ua)
![GitHub release (latest SemVer including pre-releases)](https://img.shields.io/github/v/release/fabasoad/nsfw-detection-action?include_prereleases)
![functional-tests](https://github.com/fabasoad/nsfw-detection-action/actions/workflows/functional-tests.yml/badge.svg)
![security](https://github.com/fabasoad/nsfw-detection-action/actions/workflows/security.yml/badge.svg)
![linting](https://github.com/fabasoad/nsfw-detection-action/actions/workflows/linting.yml/badge.svg)

This action checks each modified and added file with the extensions that is defined
in action configuration and failed in case of threshold of NSFW check is greater
or equals to the threshold defined in action configuration. NSFW detection runs
by chosen provider.

## Contents

<!-- prettier-ignore-start -->
<!-- TOC -->
* [NSFW detection action](#nsfw-detection-action)
  * [Contents](#contents)
  * [Providers](#providers)
    * [API4AI](#api4ai)
    * [Clarifai](#clarifai)
    * [Cloudmersive](#cloudmersive)
    * [DeepAI](#deepai)
    * [Hive](#hive)
    * [Imagga](#imagga)
    * [OpenAI](#openai)
    * [PicPurify](#picpurify)
    * [SightEngine](#sightengine)
    * [Supported extensions](#supported-extensions)
  * [Supported OS](#supported-os)
  * [Prerequisites](#prerequisites)
  * [Inputs](#inputs)
  * [Outputs](#outputs)
  * [Contributions](#contributions)
<!-- TOC -->
<!-- prettier-ignore-end -->

## Providers

### API4AI

Identifier is `api4ai`. Sign up to [API4AI](https://api4.ai/) official
website, subscribe to the NSFW Image Recognition API and copy your API key
from the dashboard.

### Clarifai

Identifier is `clarifai`. Sign up to [Clarifai](https://www.clarifai.com/)
official website. Then create a Personal Access Token in your account
security settings and copy it. The value of the `nsfw` concept of Clarifai's
public NSFW model is used as the NSFW detection score.

### Cloudmersive

Identifier is `cloudmersive`. Sign up to [Cloudmersive](https://cloudmersive.com/)
official website. Then go to [API Keys](https://account.cloudmersive.com/keys)
page, create a new one and copy it.

### DeepAI

Identifier is `deepai`. Sign up to [DeepAI](https://deepai.org/) official
website. Then go to [API Keys](https://deepai.org/dashboard) page, create a
new one and copy it. Note that the NSFW detector endpoint requires a DeepAI
Pro subscription, there is no free tier for it.

### Hive

Identifier is `hive`. Sign up to [Hive](https://thehive.ai/) official
website and copy the API key of your Visual Moderation project. Note that
Hive Visual Moderation requires an annual contract for production use, the
self-serve V3 playground key is limited to developer testing. The maximum of
the `general_nsfw` and `general_suggestive` class scores is used as the NSFW
detection score.

### Imagga

Identifier is `imagga`. Sign up to [Imagga](https://imagga.com/) official
website. Then go to the dashboard and copy your API key and API secret. This
provider requires to provide 2 API identifiers, so please put them into
`api-key` parameter separated by comma. For example, `api-key` should be
_123456,abcdef_ if your API key is _123456_ and your API secret is _abcdef_.
The maximum of the `explicit` and `suggestive` category confidences of the
Adult Content Detection categorizer is used as the NSFW detection score.

### OpenAI

Identifier is `openai`. Sign up to [OpenAI](https://openai.com/) official
website. Then go to [API Keys](https://platform.openai.com/api-keys) page,
create a new one and copy it. This provider uses the
[Moderation API](https://platform.openai.com/docs/guides/moderation) with the
`omni-moderation-latest` model, and the value of the `sexual` category is used
as the NSFW detection score. The Moderation API supports jpeg, png, gif and
webp images, so files with other extensions (e.g. tiff, bmp from the default
`extensions` list) cannot be classified by this provider.

### PicPurify

Identifier is `picpurify`. Sign up to [PicPurify](https://www.picpurify.com/)
official website. Then go to [API Keys](https://www.picpurify.com/apikey.html)
page and copy `API key` that is located on the top of the page.

### SightEngine

Identifier is `sightengine`. Sign up to [SightEngine](https://sightengine.com/)
official website. Then go to [Get Started](https://dashboard.sightengine.com/getstarted)
page and copy API user and API secret from the examples provided. This provider
requires to provide 2 API identifiers, so please put them into `api-key` parameter
separated by comma. For example, `api-key` should be _123456,abcdef_ if your
`api_user` is _123456_ and `api_secret` is _abcdef_.

### Supported extensions

<!-- prettier-ignore-start -->
| Provider     | Supported extensions                 |
|--------------|--------------------------------------|
| API4AI       | jpeg, jpg, png                       |
| Clarifai     | jpeg, jpg, png, gif, webp, tiff, bmp |
| Cloudmersive | jpeg, jpg, png, gif, webp, tiff, bmp |
| DeepAI       | jpeg, jpg, png, gif, webp, tiff, bmp |
| Hive         | jpeg, jpg, png, gif, webp            |
| Imagga       | jpeg, jpg, png, gif, webp            |
| OpenAI       | jpeg, jpg, png, gif, webp            |
| PicPurify    | jpeg, jpg, png, gif, webp, tiff, bmp |
| SightEngine  | jpeg, jpg, png, gif, webp, tiff, bmp |
<!-- prettier-ignore-end -->

If an unsupported extension is requested for the chosen provider, the action
prints a warning and files with that extension are not classified. If none of
the requested extensions is supported by the provider, the action fails
during input validation.

## Supported OS

<!-- prettier-ignore-start -->
| OS      |                    |
|---------|--------------------|
| Windows | :white_check_mark: |
| Linux   | :white_check_mark: |
| macOS   | :white_check_mark: |
<!-- prettier-ignore-end -->

## Prerequisites

The following tools have to be installed for successful work of this GitHub Action:
[curl](https://curl.se), [awk](https://en.wikipedia.org/wiki/AWK).

## Inputs

```yaml
- uses: fabasoad/nsfw-detection-action@v3
  with:
    # (Required) Provider identifier.
    provider: "picpurify"
    # (Required) API key required for the selected provider.
    api-key: ${{ secrets.PICPURIFY_API_KEY }}
    # (Required) The action will fail if the NSFW detection value is greater
    # than or equal to this parameter.
    threshold: "0.6"
    # (Optional) Comma-separated list of file extensions for NSFW detection.
    # Defaults to "jpeg,jpg,png,gif,webp,tiff,bmp".
    extensions: "jpg,png,gif"
    # (Optional) Comma-separated types of changes made during work on the branch.
    # Defaults to "added,copied,modified,renamed".
    types: "added,modified"
```

## Outputs

None.

## Contributions

![Alt](https://repobeats.axiom.co/api/embed/45a9ac4850583b5ce74634f877915763852aaea7.svg "Repobeats analytics image")
