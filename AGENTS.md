# Board repository boundary

Own Lyra Plus board/OS identity, resource capabilities, toolchain facts and SPI
driver preparation. This is RK3506G2 Lyra Plus, not Lyra Zero W. Keep application
names, peripheral roles, wiring assignments, GStreamer features and discovery
ports in Products. Resource inventory is a conservative documented subset.
SDKs, OS images, built modules and machine addresses remain external.
`profile.env` is rendered into a Product artifact from the selected JSON profile;
it is not an authored file in this repository. Never execute preparation against
a board as part of offline validation.
