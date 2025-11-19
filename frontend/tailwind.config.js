/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        pokemon: {
          red: '#EF5350',
          blue: '#42A5F5',
          green: '#66BB6A',
          yellow: '#FFEE58',
          purple: '#AB47BC'
        }
      }
    },
  },
  plugins: [],
}