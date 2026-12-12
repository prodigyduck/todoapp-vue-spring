<template>
  <v-app theme="thingsTheme">
    <router-view />
  </v-app>
</template>

<script setup>
</script>

<style>
@import url('https://fonts.googleapis.com/css2?family=Merriweather:wght@400;700&family=Sora:wght@300;400;600;700&display=swap');

:root {
  /* Things3-inspired design tokens */
  --font-display: 'Merriweather', serif;
  --font-body: 'Sora', system-ui, -apple-system, 'Segoe UI', 'Helvetica Neue', sans-serif;

  /* Color (warm, natural) */
  --bg-base: #FBF8F6;            /* warm ivory */
  --surface: #FFFFFF;            /* white surfaces */
  --surface-variant: #FCF9F6;    /* slightly warm */
  --text-primary: #2E2A26;      /* near-black, warm */
  --text-muted: #71665E;        /* warm gray */

  --accent: #C26A45;            /* terracotta accent */
  --accent-700: #9F4F34;
  --accent-16: rgba(194,106,69,0.16);
  --accent-08: rgba(194,106,69,0.08);

  --border: rgba(80,70,64,0.08);
  --divider: rgba(80,70,64,0.06);

  /* Spacing (generous) */
  --space-1: 6px;
  --space-2: 12px;
  --space-3: 18px;
  --space-4: 24px;
  --space-5: 32px;
  --space-6: 48px;

  /* Radii & shadows */
  --radius-sm: 10px;
  --radius-md: 14px;
  --radius-lg: 18px;
  --shadow-subtle: 0 8px 20px rgba(36,30,26,0.06);
  --shadow-focus: 0 10px 30px rgba(194,106,69,0.08);

  /* Motion */
  --transition-short: 220ms;
  --transition-medium: 280ms;

  --sidebar-width: 260px;
  --detail-width: 380px;
}

/* Global base */
* { box-sizing: border-box; }
html, body, #app { height: 100%; }
body {
  margin: 0;
  font-family: var(--font-body);
  background: var(--bg-base);
  color: var(--text-primary);
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
  font-size: 15px;
  line-height: 1.45;
}

/* Headings */
h1, .heading { font-family: var(--font-display); font-weight: 700; margin: 0; }

/* Centered content helper */
.container-centered { max-width: 880px; margin: 0 auto; padding: var(--space-4); }

/* Vuetify visual alignment with Things3 */
.v-application { background: var(--bg-base) !important; color: var(--text-primary) !important; }

.v-card, .v-sheet { background: var(--surface) !important; border: 1px solid var(--border) !important; border-radius: var(--radius-md) !important; box-shadow: var(--shadow-subtle) !important; }

/* Buttons: soft, pill-like */
.v-btn { border-radius: 999px !important; transition: all var(--transition-short) cubic-bezier(.2,.8,.2,1) !important; text-transform: none !important; font-weight: 600 !important; }
.v-btn.theme--light.primary { background: var(--accent) !important; color: #fff !important; }
.v-btn--variant-text { color: var(--accent) !important; }

/* Inputs: floating surfaces */
.v-text-field .v-field { background: linear-gradient(180deg, rgba(255,255,255,0.6), rgba(255,255,255,0.6)) !important; border-radius: var(--radius-lg) !important; border: 1px solid transparent !important; transition: box-shadow var(--transition-medium) ease, border-color var(--transition-short) ease !important; }
.v-text-field .v-field__input { padding: 14px 16px !important; }
.v-text-field:hover .v-field, .v-text-field.v-text-field--focused .v-field { box-shadow: var(--shadow-focus) !important; border-color: var(--accent-08) !important; }

/* Subtle thin dividers */
.divider-thin { height: 1px; background: linear-gradient(90deg, rgba(0,0,0,0.04), rgba(0,0,0,0.02)); margin: var(--space-2) 0; }

/* Badge */
.badge-soft { background: rgba(0,0,0,0.04); color: var(--text-muted); padding: 4px 8px; border-radius: 999px; font-weight: 600; font-size: 12px; }

/* Focus ring */
.focus-ring { outline: 3px solid rgba(194,106,69,0.12); outline-offset: 4px; border-radius: 12px; }

/* Kbd */
kbd { background: rgba(0,0,0,0.06); border-radius: 6px; padding: 4px 7px; font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, monospace; font-size: 12px; color: var(--text-muted); }
</style>
