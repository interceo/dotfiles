{ swaynotificationcenter }:
swaynotificationcenter.overrideAttrs (old: {
  # Compact previews, omit mark-as-read, and preserve raw avatar proportions.
  patches = (old.patches or [ ]) ++ [ ./compact-notifications.patch ];
})
