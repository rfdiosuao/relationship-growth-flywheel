import React from "react";
import { hydrateRoot } from "react-dom/client";
import "@fontsource-variable/noto-sans-sc";
import "@fontsource-variable/jetbrains-mono";
import { App } from "./App.jsx";
import "./styles.css";

hydrateRoot(document.getElementById("root"),
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
