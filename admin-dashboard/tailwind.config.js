/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          50:  '#fff1f1',
          100: '#ffe0e0',
          200: '#ffc6c6',
          400: '#f87272',
          500: '#e53935',
          600: '#c62828',
          700: '#8b0000',
          800: '#5c0000',
          900: '#3b0000',
        },
        orange: { DEFAULT: '#ff7043', light: '#ff8a65' },
      },
      backgroundImage: {
        'brand-gradient': 'linear-gradient(135deg, #8b0000 0%, #3b0000 100%)',
        'card-gradient':  'linear-gradient(135deg, #ef5350 0%, #ff8a65 100%)',
      },
    },
  },
  plugins: [],
}
