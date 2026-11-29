-- Search/overview: only blur fully opaque pixels. With the default 0.6 the antialiased
-- edge of the rounded search pill gets the (bright, xray) blurred wallpaper behind it,
-- which shows up as white dots on the outline over dark backgrounds.
hl.layer_rule({ match = { namespace = "quickshell:overview" }, ignore_alpha = 0.97 })
