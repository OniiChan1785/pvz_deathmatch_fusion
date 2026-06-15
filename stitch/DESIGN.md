---
name: Garden Defense
colors:
  surface: '#fbfbe2'
  surface-dim: '#dbdcc3'
  surface-bright: '#fbfbe2'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f5dc'
  surface-container: '#efefd7'
  surface-container-high: '#eaead1'
  surface-container-highest: '#e4e4cc'
  on-surface: '#1b1d0e'
  on-surface-variant: '#3f4a3c'
  inverse-surface: '#303221'
  inverse-on-surface: '#f2f2d9'
  outline: '#6f7a6b'
  outline-variant: '#becab9'
  surface-tint: '#006e1c'
  primary: '#006e1c'
  on-primary: '#ffffff'
  primary-container: '#4caf50'
  on-primary-container: '#003c0b'
  inverse-primary: '#78dc77'
  secondary: '#7a5649'
  on-secondary: '#ffffff'
  secondary-container: '#fdcdbc'
  on-secondary-container: '#795548'
  tertiary: '#695f00'
  on-tertiary: '#ffffff'
  tertiary-container: '#bdad00'
  on-tertiary-container: '#474000'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#94f990'
  primary-fixed-dim: '#78dc77'
  on-primary-fixed: '#002204'
  on-primary-fixed-variant: '#005313'
  secondary-fixed: '#ffdbcf'
  secondary-fixed-dim: '#ebbcac'
  on-secondary-fixed: '#2e150b'
  on-secondary-fixed-variant: '#603f33'
  tertiary-fixed: '#f9e534'
  tertiary-fixed-dim: '#dbc90a'
  on-tertiary-fixed: '#201c00'
  on-tertiary-fixed-variant: '#4f4800'
  background: '#fbfbe2'
  on-background: '#1b1d0e'
  surface-variant: '#e4e4cc'
typography:
  headline-xl:
    fontFamily: Bricolage Grotesque
    fontSize: 48px
    fontWeight: '800'
    lineHeight: '1.1'
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 32px
    fontWeight: '800'
    lineHeight: '1.2'
  headline-lg-mobile:
    fontFamily: Bricolage Grotesque
    fontSize: 28px
    fontWeight: '800'
    lineHeight: '1.2'
  body-lg:
    fontFamily: Rubik
    fontSize: 18px
    fontWeight: '400'
    lineHeight: '1.6'
  body-md:
    fontFamily: Rubik
    fontSize: 16px
    fontWeight: '400'
    lineHeight: '1.5'
  label-bold:
    fontFamily: Bricolage Grotesque
    fontSize: 14px
    fontWeight: '700'
    lineHeight: '1.0'
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 8px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 48px
  container-max: 1200px
---

## Brand & Style

This design system is built upon a **Vibrant Cartoon / Tactile** aesthetic, capturing the whimsical conflict between lush flora and comedic undeath. The brand personality is energetic, lighthearted, and highly expressive, moving away from corporate rigidity in favor of organic, hand-drawn character.

The visual style leverages physical metaphors—wood planks, mossy stones, and fertile soil—to create a sense of place. It utilizes heavy outlines, exaggerated proportions, and high-saturation accents to evoke the feeling of a high-energy strategy game. The target audience seeks engagement, playfulness, and a break from the monotonous "flat" web.

Key principles:
- **Organic over Geometric:** Avoid perfect circles or squares; prefer slight irregularities.
- **Dimensionality:** Elements should feel like they can be clicked or pushed, using heavy shadows and inner glows to simulate depth.
- **Narrative UI:** Every component should feel like an artifact from the game world.

## Colors

The palette is rooted in a naturalistic but "cranked up" spectrum.
- **Primary (Lush Green):** Used for growth, positive actions, and "Plant" themed elements.
- **Secondary (Dirt Brown):** Used for containers, borders, and "Ground" structures.
- **Tertiary (Sunflower Yellow):** Used for highlights, currency, and high-attention call-to-actions.
- **Accent (Zombie Purple):** A desaturated, slightly sickly purple used for alerts, "Enemy" themed areas, or secondary navigation.
- **Neutral (Parchment/Bone):** Instead of pure white, use a warm off-white (#F5F5DC) for backgrounds to maintain the organic, hand-drawn feel.

Color application should utilize high-contrast borders (often a darker shade of the fill color) rather than soft shadows to define edges.

## Typography

The typography strategy focuses on "character." 

**Bricolage Grotesque** is chosen for headlines and labels because of its quirky, irregular weight distribution that mimics hand-lettered signage. Use it in all-caps for buttons and major headers to maximize the "cartoon" impact.

**Rubik** serves as the body font. Its rounded corners complement the overall shape language while maintaining high legibility for longer descriptions or instructions.

For a true game-like feel, apply a 2px dark-brown text shadow or a thick "stroke" (using `-webkit-text-stroke`) to headlines to make them pop against busy backgrounds.

## Layout & Spacing

The layout philosophy is a **Fixed, Structured Grid** with "Wobble." While the underlying system uses a standard 12-column grid for alignment, individual components should have slight rotational offsets (1-2 degrees) or asymmetrical padding to avoid a sterile, robotic look.

- **Margins:** Generous outer margins (48px+) keep the focus on the central "game board" content.
- **Density:** Medium-low density. Allow elements "room to breathe" as if they were placed on a lawn.
- **Breakpoints:** 
  - Mobile (<768px): Single column, cards span full width.
  - Desktop (>1024px): Multi-column with fixed maximum width to prevent the UI from feeling over-stretched.

## Elevation & Depth

This system avoids realistic ambient shadows in favor of **Cartoony Block Shadows**. 

1.  **Hard Drop Shadows:** Instead of blurs, use solid color offsets (e.g., 4px down, 0px blur) in a darker shade of the background.
2.  **Inner Glows:** Use slight, light-colored inner shadows on the top edge of buttons to simulate a "beveled" look, like a carved piece of wood or a raised stone.
3.  **Stacked Tiers:** Use "Parchment" layers on top of "Dirt" layers. The further "up" an element is, the thicker its hard-drop shadow should be.

## Shapes

The shape language is **Organic and Imperfect**.
- **Corner Radii:** Use the `rounded-lg` (1rem) as the base. However, standard CSS `border-radius` should be supplemented with `clip-path` or SVG masks where possible to create "rough edges" that look like splintered wood or chipped stone.
- **Borders:** Every container must have a visible border (3px-5px). Use a dark brown (#4E342E) for wooden elements and a dark green (#1B5E20) for plant elements.

## Components

### Buttons
Buttons are the "tactile" stars of this design system.
- **Primary (Wood):** Brown background, light brown top-border (bevel), and a dark brown bottom-offset shadow. Text is white or yellow with a dark outline.
- **Secondary (Stone):** Grey-green background with "moss" (small green circle accents) in the corners.
- **Hover State:** The button should move 2px down (canceling the shadow offset) to look "pressed."

### Cards & Containers
Containers should look like garden plots or wooden crates.
- **Header Cards:** Use a wooden plank texture (horizontal lines) for the title bar.
- **Main Content:** A light parchment background with a thick, irregular border.

### Input Fields
Inputs should look like "holes" in the UI. 
- Use a dark internal shadow (`inset`) to make the input area look recessed into the wooden or grassy surface.
- Focus state: A bright Sunflower Yellow glow around the border.

### Progress Bars
Progress bars are styled as "vines." As the percentage increases, the green bar grows, ending in a small leaf or flower icon at the tip of the progress.

### Chips/Badges
Small seed packets or leaves. Each chip has a single "stem" line connecting it to its parent element.