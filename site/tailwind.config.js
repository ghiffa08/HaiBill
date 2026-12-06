/** @type {import('tailwindcss').Config} */
export default {
  darkMode: ['selector', '[data-theme="dark"]'],
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx,html}",
  ],
  theme: {
    extend: {
      colors: {
        coral: {
          50: '#FFF4EF',
          100: '#FFE6DC',
          200: '#FFCCB8',
          300: '#FFAD8E',
          400: '#FF986A',
          500: '#FF8552',
          600: '#F06A35',
          700: '#CC5021',
        },
        beige: {
          50: '#FAF8F6',
          100: '#F4EFEA',
          200: '#EAE4DF',
        },
        slatebg: {
          800: '#232834',
          900: '#171A23',
          950: '#11141B',
        },
      },
      fontFamily: {
        sans: ['"Plus Jakarta Sans"', 'Inter', 'system-ui', '-apple-system', 'sans-serif'],
        mono: ['"JetBrains Mono"', 'ui-monospace', 'SFMono-Regular', 'monospace'],
      },
      boxShadow: {
        'ultra': '0 24px 60px -15px rgba(24, 30, 44, 0.07), 0 4px 16px -4px rgba(24, 30, 44, 0.03)',
        'ultra-dark': '0 24px 60px -15px rgba(0, 0, 0, 0.45), 0 4px 16px -4px rgba(0, 0, 0, 0.25)',
        'coral-glow': '0 14px 34px -8px rgba(255, 133, 82, 0.42)',
      },
    },
  },
  plugins: [],
};
