import { expect, test } from "vitest";

import { PACKAGE_NAME } from "../src/index";

// Placeholder test: proves that the test setup works.
test("exports the package name", () => {
  expect(PACKAGE_NAME).toBe("@agentguard/sdk-react");
});
