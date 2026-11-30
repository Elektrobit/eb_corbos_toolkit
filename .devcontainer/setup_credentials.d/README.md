# Credential Setup Helpers

These files setup `.netrc`-style credentials, one for each source.
Their names start with the delivery-type (public, core, internal).
The ones that do not belong to a specific delivery are deleted from it before packaging.
Files which are not present are not executed during setup.
For public deliveries, typically no files remain; in other words, scripts named `public_*.sh` do not make any sense.
