/** @type {import("tailwindcss").Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      fontFamily: {
        heading: ["Sora", "sans-serif"],
        body: ["Manrope", "sans-serif"],
      },
      colors: {
        brand: {
          50: "#eefaf6",
          100: "#d8f3e8",
          200: "#b0e7d2",
          300: "#7ad4b4",
          400: "#47bd95",
          500: "#229f78",
          600: "#188161",
          700: "#16684f",
          800: "#15523f",
          900: "#124336",
        },
        accent: {
          500: "#f59e0b",
          600: "#d97706",
        },
      },
      boxShadow: {
        soft: "0 10px 35px rgba(16, 24, 40, 0.08)",
      },
      backgroundImage: {
        "hero-glow":
          "radial-gradient(circle at 20% 10%, rgba(34,159,120,0.32), transparent 35%), radial-gradient(circle at 80% 0%, rgba(245,158,11,0.22), transparent 30%)",
      },
    },
  },
  plugins: [],
};
