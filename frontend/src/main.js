import { createApp } from 'vue'
import { createVuetify } from 'vuetify'
import * as components from 'vuetify/components'
import * as directives from 'vuetify/directives'
import 'vuetify/styles'
import { aliases, mdi } from 'vuetify/iconsets/mdi'
import '@mdi/font/css/materialdesignicons.css'
import App from './App.vue'
import router from './router'

// Things3-inspired Theme (warm, minimal)
const thingsTheme = {
  dark: false,
  colors: {
    background: '#FBF8F6',
    surface: '#FFFFFF',
    primary: '#C26A45', // terracotta accent
    'primary-darken-1': '#9F4F34',
    secondary: '#71665E',
    'secondary-lighten-1': '#A9988F',
    error: '#D13438',
    info: '#C26A45',
    success: '#2A7F62',
    warning: '#E3A13A',
    'surface-variant': '#FCF9F6',
    'on-surface-variant': '#2E2A26',
    '--accent-08': 'rgba(194,106,69,0.08)',
    '--accent-16': 'rgba(194,106,69,0.16)'
  },
}

const vuetify = createVuetify({
  components,
  directives,
  icons: {
    defaultSet: 'mdi',
    aliases,
    sets: {
      mdi,
    },
  },
  theme: {
    defaultTheme: 'thingsTheme',
    themes: {
      thingsTheme,
    }
  },
  defaults: {
    VBtn: {
      variant: 'tonal',
      density: 'comfortable',
      rounded: 'pill',
      elevation: 0,
    },
    VList: {
      density: 'comfortable',
    },
    VCard: {
      flat: false,
      rounded: 'lg',
      elevation: 1,
    },
    VTextField: {
      variant: 'outlined',
      density: 'comfortable'
    }
  },
})

const app = createApp(App)

app.use(router)
app.use(vuetify)

app.mount('#app')
