type: Changed

**Pure-Formula Atelier native HTTPS and streaming archive downloads.** Replaced hand-rolled raw socket HTTP fetching with `formula:http` buffered and streaming clients, adding TLS 1.3 HTTPS, DNS resolution, and automatic HTTP redirect following while dropping the duplicate 32 MiB receive slab.
