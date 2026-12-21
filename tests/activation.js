const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");
const context = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(__dirname, "../.config/qs/core/Activation.js"), "utf8"), context);

let focused = 0;
let opened = 0;
const windows = [{ appId: "org.example", activate() { focused++; } }];
const notification = {
    desktopEntry: "org.example.desktop",
    actions: [{ identifier: "delete", invoke() { assert.fail("unexpected delete"); } }]
};

context.openNotification(windows, notification);
assert.equal(focused, 1);
notification.actions.push({ identifier: "default", invoke() { opened++; } });
context.openNotification(windows, notification);
assert.equal(opened, 1);
assert.equal(focused, 1);
context.focus(windows, "unmatched");
assert.equal(focused, 1);
console.log("Notification tests passed");
