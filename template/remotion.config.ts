import { Config } from "@remotion/cli/config";

Config.setVideoImageFormat("jpeg");
Config.setOverwriteOutput(false);
Config.setConcurrency(null); // use all cores
// Template convention: assets live under ./assets, and components call
// staticFile("assets/...") with paths relative to the project root.
Config.setPublicDir(".");
