/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./pages/**/*.{js,ts,jsx,tsx}",
    "./components/**/*.{js,ts,jsx,tsx}",
  ],
  darkMode: 'class',
  theme: {
    extend: {
      colors: {
        // Tema Valor (Rojo)
        valor: {
          primary: '#ef4444',
          secondary: '#dc2626',
          accent: '#fecaca',
        },
        // Tema Mystic (Azul)
        mystic: {
          primary: '#3b82f6',
          secondary: '#2563eb',
          accent: '#dbeafe',
        },
        // Tema Instinct (Amarillo)
        instinct: {
          primary: '#eab308',
          secondary: '#ca8a04',
          accent: '#fef9c3',
        },
        // Variables CSS
        background: 'var(--background)',
        foreground: 'var(--foreground)',
        card: 'var(--card)',
        'card-foreground': 'var(--card-foreground)',
        muted: 'var(--muted)',
        'muted-foreground': 'var(--muted-foreground)',
        primary: 'var(--primary)',
        secondary: 'var(--secondary)',
        accent: 'var(--accent)',
      },
      borderRadius: {
        'xl': '1rem',
        '2xl': '1.5rem',
      },
      boxShadow: {
        'soft': '0 2px 15px -3px rgba(0, 0, 0, 0.1), 0 10px 20px -2px rgba(0, 0, 0, 0.04)',
      }
    },
  },
  plugins: [],
}