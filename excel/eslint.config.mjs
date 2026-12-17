import { existsSync } from "node:fs";
import { createRequire } from "node:module";
import { homedir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const tools = process.env.RICEMATH_JS_TOOLS ?? join(homedir(), ".local/share/ricemath-js-tools");
const require = createRequire(join(tools, "package.json"));
const tseslint = require("typescript-eslint");
const ts = require("typescript");

const root = dirname(fileURLToPath(import.meta.url));
const parsed = ts.parseJsonConfigFileContent(
  ts.readConfigFile(join(root, "tsconfig.json"), ts.sys.readFile).config,
  ts.sys,
  root,
);
const typeRoot = join(tools, "node_modules/@types");
const options = existsSync(join(typeRoot, "node"))
  ? { ...parsed.options, types: ["node"], typeRoots: [typeRoot] }
  : parsed.options;
const files = [...parsed.fileNames, ...ts.sys.readDirectory(join(root, "tests"), [".ts"])];
const program = ts.createProgram(files, options);

// The gate runs eslint from the repository root, so the patterns must not depend on the base path.
const typed = ["**/src/**/*.ts", "**/tests/**/*.ts"];
const scoped = (configs) => configs.map((c) => ({ ...c, files: typed }));

export default tseslint.config(
  ...scoped(tseslint.configs.strictTypeChecked),
  ...scoped(tseslint.configs.stylisticTypeChecked),
  {
    files: typed,
    languageOptions: { parserOptions: { programs: [program] } },
    rules: {
      "no-warning-comments": "error",
      "@typescript-eslint/explicit-function-return-type": "error",
      "max-lines-per-function": ["error", 80],
      complexity: ["error", 20],
    },
  },
);
