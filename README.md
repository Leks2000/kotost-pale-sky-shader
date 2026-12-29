<img src="icon.png" width="104" alt="Pale Sky" align="right">

# Kotost · Pale Sky

A native WGSL shader pack for Horizon 26.3. Pale lavender clouds drift above warm, hazy valleys. The foreground stays dark enough to frame distant silhouettes against the morning sky.

[Download Pale Sky 0.2.0](https://github.com/Leks2000/kotost-pale-sky-shader/releases/download/v0.2.0/Kotost-PaleSky-0.2.0.hshader) · [MIT license](LICENSE)

## Installation

1. Place the .hshader file in your profile’s shaderpacks folder. Keep one version of Pale Sky there.
2. Select **Kotost · Pale Sky** under Video Settings → Shaders → Shader Packs.
3. Turn off the game’s clouds to keep a single cloud layer. Leave the sky enabled.

Best viewed in the Overworld shortly after sunrise. The effect fades in rain and turns off at night, underwater and in other dimensions. It does not extend render distance. Use a Horizon build with Shader API 0.2 and the frame.fog_render field. Some early builds lack this field.

## Controls

| Option | Default | Effect |
|---|---:|---|
| Слоистые облака | 0.88 | Cloud cover |
| Воздушная дымка | 0.60 | Distance haze |
| Насыщенность | 0.44 | Saturation |
| Солнечный ореол | 0.80 | Sun halo |
| Мягкие тени | 0.40 | Shadow strength. Set to zero to skip the shadow map. |

## Building from source

~~~sh
horizon-shader check ./pale_sky
horizon-shader pack ./pale_sky --out ./Kotost-PaleSky-0.2.0.hshader
cargo horizon-mod check ./Kotost-PaleSky-0.2.0.hshader
~~~

Release SHA-256 `2e3448e980fc40443e2d7d74cc458dfba3e52b2668ba545cbdb73d8aa5a74118`

## Установка

Положите .hshader в папку shaderpacks профиля и выберите Kotost · Pale Sky в настройках видео. Отключите штатные облака, чтобы оставить один слой. Для снижения нагрузки выставьте «Мягкие тени» в ноль. Эффект работает днём в обычном мире.
