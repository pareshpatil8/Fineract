/**
 * Copyright since 2025 Mifos Initiative
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

/** @type {import('tailwindcss').Config} */
module.exports = {
  mode: process.env.TAILWIND_MODE ? 'jit' : '',
  darkMode: ['class', '.dark-theme'],
  content: [
    './src/app/**/*.{html,js,ts}',
    './index.html'
  ],
  theme: {
    extend: {
      colors: {
        // Primary
        primary: {
          DEFAULT: 'var(--md-sys-color-primary)',
          container: 'var(--md-sys-color-primary-container)',
          fixed: 'var(--md-sys-color-primary-fixed)',
          'fixed-dim': 'var(--md-sys-color-primary-fixed-dim)',
        },
        'on-primary': {
          DEFAULT: 'var(--md-sys-color-on-primary)',
          container: 'var(--md-sys-color-on-primary-container)',
          fixed: 'var(--md-sys-color-on-primary-fixed)',
          'fixed-variant': 'var(--md-sys-color-on-primary-fixed-variant)',
        },

        // Secondary
        secondary: {
          DEFAULT: 'var(--md-sys-color-secondary)',
          container: 'var(--md-sys-color-secondary-container)',
          fixed: 'var(--md-sys-color-secondary-fixed)',
          'fixed-dim': 'var(--md-sys-color-secondary-fixed-dim)',
        },
        'on-secondary': {
          DEFAULT: 'var(--md-sys-color-on-secondary)',
          container: 'var(--md-sys-color-on-secondary-container)',
          fixed: 'var(--md-sys-color-on-secondary-fixed)',
          'fixed-variant': 'var(--md-sys-color-on-secondary-fixed-variant)',
        },

        // Tertiary
        tertiary: {
          DEFAULT: 'var(--md-sys-color-tertiary)',
          container: 'var(--md-sys-color-tertiary-container)',
        },
        'on-tertiary': {
          DEFAULT: 'var(--md-sys-color-on-tertiary)',
          container: 'var(--md-sys-color-on-tertiary-container)',
        },

        // Error
        error: {
          DEFAULT: 'var(--md-sys-color-error)',
          container: 'var(--md-sys-color-error-container)',
        },
        'on-error': {
          DEFAULT: 'var(--md-sys-color-on-error)',
          container: 'var(--md-sys-color-on-error-container)',
        },

        // Surface
        surface: {
          DEFAULT: 'var(--md-sys-color-surface)',
          variant: 'var(--md-sys-color-surface-variant)',
          dim: 'var(--md-sys-color-surface-dim)',
          bright: 'var(--md-sys-color-surface-bright)',
          'container-lowest': 'var(--md-sys-color-surface-container-lowest)',
          'container-low': 'var(--md-sys-color-surface-container-low)',
          container: 'var(--md-sys-color-surface-container)',
          'container-high': 'var(--md-sys-color-surface-container-high)',
          'container-highest': 'var(--md-sys-color-surface-container-highest)',
          tint: 'var(--md-sys-color-surface-tint)',
        },
        'on-surface': {
          DEFAULT: 'var(--md-sys-color-on-surface)',
          variant: 'var(--md-sys-color-on-surface-variant)',
        },

        // Inverse
        'inverse-surface': 'var(--md-sys-color-inverse-surface)',
        'inverse-on-surface': 'var(--md-sys-color-inverse-on-surface)',
        'inverse-primary': 'var(--md-sys-color-inverse-primary)',

        // Outline
        outline: {
          DEFAULT: 'var(--md-sys-color-outline)',
          variant: 'var(--md-sys-color-outline-variant)',
        },

        // Background
        background: 'var(--md-sys-color-background)',
        'on-background': 'var(--md-sys-color-on-background)',

        // Scrim
        scrim: 'var(--md-sys-color-scrim)',

        // Status (application-specific semantic colors)
        status: {
          active: 'var(--md-sys-color-status-active)',
          inactive: 'var(--md-sys-color-status-inactive)',
          pending: 'var(--md-sys-color-status-pending)',
          approved: 'var(--md-sys-color-status-approved)',
          deleted: 'var(--md-sys-color-status-deleted)',
          overdue: 'var(--md-sys-color-status-overdue)',
          matured: 'var(--md-sys-color-status-matured)',
          overpaid: 'var(--md-sys-color-status-overpaid)',
          chargeoff: 'var(--md-sys-color-status-chargeoff)',
          transfer: 'var(--md-sys-color-status-transfer)',
          'transfer-progress': 'var(--md-sys-color-status-transfer-progress)',
          'transfer-hold': 'var(--md-sys-color-status-transfer-hold)',
        },
      },

      fontFamily: {
        sans: ['var(--md-sys-typescale-font-family)'],
      },

      fontSize: {
        'display-lg': ['var(--md-sys-typescale-display-large-size)', {
          lineHeight: 'var(--md-sys-typescale-display-large-line-height)',
          fontWeight: 'var(--md-sys-typescale-display-large-weight)',
          letterSpacing: 'var(--md-sys-typescale-display-large-tracking)',
        }],
        'display-md': ['var(--md-sys-typescale-display-medium-size)', {
          lineHeight: 'var(--md-sys-typescale-display-medium-line-height)',
          fontWeight: 'var(--md-sys-typescale-display-medium-weight)',
          letterSpacing: 'var(--md-sys-typescale-display-medium-tracking)',
        }],
        'display-sm': ['var(--md-sys-typescale-display-small-size)', {
          lineHeight: 'var(--md-sys-typescale-display-small-line-height)',
          fontWeight: 'var(--md-sys-typescale-display-small-weight)',
          letterSpacing: 'var(--md-sys-typescale-display-small-tracking)',
        }],
        'headline-lg': ['var(--md-sys-typescale-headline-large-size)', {
          lineHeight: 'var(--md-sys-typescale-headline-large-line-height)',
          fontWeight: 'var(--md-sys-typescale-headline-large-weight)',
          letterSpacing: 'var(--md-sys-typescale-headline-large-tracking)',
        }],
        'headline-md': ['var(--md-sys-typescale-headline-medium-size)', {
          lineHeight: 'var(--md-sys-typescale-headline-medium-line-height)',
          fontWeight: 'var(--md-sys-typescale-headline-medium-weight)',
          letterSpacing: 'var(--md-sys-typescale-headline-medium-tracking)',
        }],
        'headline-sm': ['var(--md-sys-typescale-headline-small-size)', {
          lineHeight: 'var(--md-sys-typescale-headline-small-line-height)',
          fontWeight: 'var(--md-sys-typescale-headline-small-weight)',
          letterSpacing: 'var(--md-sys-typescale-headline-small-tracking)',
        }],
        'title-lg': ['var(--md-sys-typescale-title-large-size)', {
          lineHeight: 'var(--md-sys-typescale-title-large-line-height)',
          fontWeight: 'var(--md-sys-typescale-title-large-weight)',
          letterSpacing: 'var(--md-sys-typescale-title-large-tracking)',
        }],
        'title-md': ['var(--md-sys-typescale-title-medium-size)', {
          lineHeight: 'var(--md-sys-typescale-title-medium-line-height)',
          fontWeight: 'var(--md-sys-typescale-title-medium-weight)',
          letterSpacing: 'var(--md-sys-typescale-title-medium-tracking)',
        }],
        'title-sm': ['var(--md-sys-typescale-title-small-size)', {
          lineHeight: 'var(--md-sys-typescale-title-small-line-height)',
          fontWeight: 'var(--md-sys-typescale-title-small-weight)',
          letterSpacing: 'var(--md-sys-typescale-title-small-tracking)',
        }],
        'body-lg': ['var(--md-sys-typescale-body-large-size)', {
          lineHeight: 'var(--md-sys-typescale-body-large-line-height)',
          fontWeight: 'var(--md-sys-typescale-body-large-weight)',
          letterSpacing: 'var(--md-sys-typescale-body-large-tracking)',
        }],
        'body-md': ['var(--md-sys-typescale-body-medium-size)', {
          lineHeight: 'var(--md-sys-typescale-body-medium-line-height)',
          fontWeight: 'var(--md-sys-typescale-body-medium-weight)',
          letterSpacing: 'var(--md-sys-typescale-body-medium-tracking)',
        }],
        'body-sm': ['var(--md-sys-typescale-body-small-size)', {
          lineHeight: 'var(--md-sys-typescale-body-small-line-height)',
          fontWeight: 'var(--md-sys-typescale-body-small-weight)',
          letterSpacing: 'var(--md-sys-typescale-body-small-tracking)',
        }],
        'label-lg': ['var(--md-sys-typescale-label-large-size)', {
          lineHeight: 'var(--md-sys-typescale-label-large-line-height)',
          fontWeight: 'var(--md-sys-typescale-label-large-weight)',
          letterSpacing: 'var(--md-sys-typescale-label-large-tracking)',
        }],
        'label-md': ['var(--md-sys-typescale-label-medium-size)', {
          lineHeight: 'var(--md-sys-typescale-label-medium-line-height)',
          fontWeight: 'var(--md-sys-typescale-label-medium-weight)',
          letterSpacing: 'var(--md-sys-typescale-label-medium-tracking)',
        }],
        'label-sm': ['var(--md-sys-typescale-label-small-size)', {
          lineHeight: 'var(--md-sys-typescale-label-small-line-height)',
          fontWeight: 'var(--md-sys-typescale-label-small-weight)',
          letterSpacing: 'var(--md-sys-typescale-label-small-tracking)',
        }],
      },

      borderRadius: {
        'none': 'var(--md-sys-shape-corner-none)',
        'xs': 'var(--md-sys-shape-corner-extra-small)',
        'sm': 'var(--md-sys-shape-corner-small)',
        'md': 'var(--md-sys-shape-corner-medium)',
        'lg': 'var(--md-sys-shape-corner-large)',
        'xl': 'var(--md-sys-shape-corner-extra-large)',
        'full': 'var(--md-sys-shape-corner-full)',
      },

      boxShadow: {
        'elevation-0': 'var(--md-sys-elevation-0)',
        'elevation-1': 'var(--md-sys-elevation-1)',
        'elevation-2': 'var(--md-sys-elevation-2)',
        'elevation-3': 'var(--md-sys-elevation-3)',
        'elevation-4': 'var(--md-sys-elevation-4)',
        'elevation-5': 'var(--md-sys-elevation-5)',
        custom: '0px 0px 50px 0px rgb(82 63 105 / 15%)',
      },

      spacing: {
        'md-0': 'var(--md-sys-spacing-0)',
        'md-1': 'var(--md-sys-spacing-1)',
        'md-2': 'var(--md-sys-spacing-2)',
        'md-3': 'var(--md-sys-spacing-3)',
        'md-4': 'var(--md-sys-spacing-4)',
        'md-5': 'var(--md-sys-spacing-5)',
        'md-6': 'var(--md-sys-spacing-6)',
        'md-8': 'var(--md-sys-spacing-8)',
        'md-10': 'var(--md-sys-spacing-10)',
        'md-12': 'var(--md-sys-spacing-12)',
        'md-16': 'var(--md-sys-spacing-16)',
        'md-20': 'var(--md-sys-spacing-20)',
        'md-24': 'var(--md-sys-spacing-24)',
      },

      transitionTimingFunction: {
        'md-standard': 'var(--md-sys-motion-easing-standard)',
        'md-emphasized': 'var(--md-sys-motion-easing-emphasized)',
        'md-emphasized-decel': 'var(--md-sys-motion-easing-emphasized-decelerate)',
        'md-emphasized-accel': 'var(--md-sys-motion-easing-emphasized-accelerate)',
      },

      transitionDuration: {
        'md-short1': 'var(--md-sys-motion-duration-short1)',
        'md-short2': 'var(--md-sys-motion-duration-short2)',
        'md-short3': 'var(--md-sys-motion-duration-short3)',
        'md-short4': 'var(--md-sys-motion-duration-short4)',
        'md-medium1': 'var(--md-sys-motion-duration-medium1)',
        'md-medium2': 'var(--md-sys-motion-duration-medium2)',
        'md-medium3': 'var(--md-sys-motion-duration-medium3)',
        'md-medium4': 'var(--md-sys-motion-duration-medium4)',
        'md-long1': 'var(--md-sys-motion-duration-long1)',
        'md-long2': 'var(--md-sys-motion-duration-long2)',
      },

      animation: {
        wiggle: 'wiggle 1s ease-in-out infinite',
        'fade-in-down': 'fade-in-down 0.3s ease-out',
        'fade-out-down': 'fade-out-down 0.3s ease-out',
        'fade-in-up': 'fade-in-up 0.3s ease-out',
        'fade-out-up': 'fade-out-up 0.3s ease-out',
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
  ],
};
