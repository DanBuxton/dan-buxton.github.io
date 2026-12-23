---
title: "Pinning a .NET development environment for reproducible builds"
date: 2026-12-23 09:00:00 +0000
categories: [Software development, .NET]
tags: [dotnet, blazor, dev-containers, docker, vscode, nuget]
description: How I would freeze a .NET teaching environment without making a specific IDE a requirement.
---

When preparing a software development module, I want students to be able to open the same solution on their own computer and on a lab machine. Moving to Blazor makes the application cross-platform, but that doesn't automatically make the development environment reproducible.

Docker Dev Containers are one possible solution. The important part is deciding precisely what needs to be pinned and proving that the configuration works from a clean checkout.

## What needs pinning?

| Component | How to record it |
| --- | --- |
| VS Code on the host | Exact release and build |
| Dev Containers extension on the host | Extension ID and version |
| Container image | Version tag and image digest |
| .NET SDK | Exact installed version in `global.json` |
| Container extensions | Extension IDs and versions in `devcontainer.json` |
| NuGet dependencies | Checked-in lock files |

The editor on the host and extensions installed inside the container are two different environments. Listing container extensions alone does not tell you which host editor or Dev Containers extension is being used.

## Pin the SDK after choosing the image

Start with the intended .NET SDK image, then run `dotnet --version` **inside the container** from the repository root. Use the printed version to create a strict SDK selection:

```bash
dotnet new globaljson --sdk-version "$(dotnet --version)" --roll-forward disable
```

Run this if the repository has no existing `global.json`. If it already has one, review and update that file instead.

A strict pin deliberately fails when the expected SDK is missing; it does not install the SDK. That is why the container image and the file must be chosen together. Capture the tested image digest, and verify architecture availability if students also use ARM-based machines.

## Pin the editor extensions

In the Dev Container configuration, the VS Code-specific extension list supports an exact version suffix:

```json
{
  "customizations": {
    "vscode": {
      "extensions": [
        "publisher.extension@1.2.3"
      ]
    }
  }
}
```

The example shows the syntax rather than a real extension or a recommended version. Replace it with the actual extension IDs and versions from a tested environment. Check the host and container inventories independently; dependencies and updates may otherwise introduce differences.

## Test the same way the build server does

Generate NuGet lock files for the projects and commit them. Then rehearse these commands from the root of a clean checkout containing the locked solution:

```bash
dotnet restore --locked-mode
dotnet build --no-restore
dotnet test --no-build --no-restore
```

For Blazor, the additional test is to run the application and open it from the host's browser. A successful build by itself does not demonstrate that port forwarding or browser access works.

I would keep a tested .NET CLI setup as a fallback. The container can make setup easier, but students should still be able to develop and test their applications without a particular editor. A pinned configuration is a reproducible baseline, not a reason to ignore security updates; updates should be made deliberately and tested as a new baseline.

## Further reading

- [Microsoft: global.json and SDK selection](https://learn.microsoft.com/en-us/dotnet/core/tools/global-json)
- [Microsoft: VS Code Dev Container extension schema](https://github.com/microsoft/vscode/blob/main/extensions/configuration-editing/schemas/devContainer.vscode.schema.json)
- [Microsoft: NuGet package lock files](https://learn.microsoft.com/en-us/nuget/consume-packages/package-references-in-project-files)
