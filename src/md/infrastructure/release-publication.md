# Release publication

The maintainer prepares a signed annotated tag locally. The master qualification records its object ID
with the product snapshot and tested Apple Silicon image. GitHub's push payload can identify the commit
without identifying the annotated tag object. The local object ID binds the qualification to the signed
annotation. Another signed tag object on the same commit needs its own qualification.
The branch push must disable automatic tag following. A local signed tag can otherwise start publication
before the branch and its qualification have run.

The first tag attempt sets the deadline for both platform jobs in master CI and for manual qualification.
Use completion times from the relevant jobs. A retry can reuse a successful earlier attempt, but cannot
move the deadline. The manual workflow has no publication path or signing key.

Read successful qualification jobs from newest to oldest, including earlier attempts of the same run.
Use the first proof that matches the signed tag object and selected products. A readable proof for a
different tag or a valid but different selection does not supersede a matching proof. Stop if the API,
artifact or snapshot cannot be read or verified. Keep the candidate list stable while reading the proofs.

The publication job creates one draft with a unique marker. It retains the ID returned by GitHub only
after it verifies the marker and draft identity. Uploads use explicit filenames and never replace an asset.
Compare the server's SHA-256, byte count and upload state with the local files, then check the complete
draft asset list. Other releases for the tag block the operation, including drafts.
Require a successful read of every page. A partial list cannot establish that the draft is safe to create
or publish.

Use the same version rule at package verification and at both publication boundaries. Before creating
the draft and before making it public, require the candidate to advance Atelier's current stable version.
Recheck the product snapshot and the signed tag after transfer. One PATCH makes the draft public as the
latest stable release and replaces its technical notes with the verified notes. GitHub does not provide a
transaction for that PATCH and the preceding reads of the tag, stable version, draft and other repositories.
The stable checks take time. After them, verify the draft identity and compare the complete list for the
same release ID with the original upload records again. Check each asset's ID, name, size, digest and
upload state. Leave the draft for inspection if the final check cannot confirm its identity or assets.

On failure before the PATCH or on explicit rejection, delete only a draft that still has the returned ID,
the expected tag and the exact marked notes. The marker includes the run, attempt and commit.
GitHub has no conditional draft deletion. If the PATCH has an uncertain result, leave the release for review.
Never search for a draft to delete by tag.
