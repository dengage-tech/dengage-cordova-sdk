#!/usr/bin/env node
/**
 * Adds or removes the DengageGeofence pod according to config.xml:
 *   <preference name="INSTALL_DENGAGE_GEOFENCE" value="true" />
 * Android reads the same preference in src/android/build.gradle.
 */
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const read = (file) => (fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '');

module.exports = function (ctx) {
    const root = ctx.opts.projectRoot;
    const iosDir = path.join(root, 'platforms', 'ios');
    const podfile = path.join(iosDir, 'Podfile');
    const original = read(podfile);
    if (!original) return;

    const enabled = (read(path.join(root, 'config.xml')).match(/<preference\b[^>]*>/g) || [])
        .some((p) => /name=["']INSTALL_DENGAGE_GEOFENCE["']/i.test(p) && /value=["']true["']/i.test(p));

    // Cordova may rewrite the Podfile, so match the pod line itself
    let contents = original.replace(/^[ \t]*pod 'DengageGeofence'.*\n/gm, '');
    if (enabled) {
        // Same source as the core Dengage pod declared in plugin.xml
        const core = contents.match(/^[ \t]*pod 'Dengage',.*$/m);
        if (!core) {
            console.warn('[cordova-plugin-dengage] Dengage pod not found, geofence not added');
            return;
        }
        contents = contents.replace(core[0], core[0] + '\n' + core[0].replace("'Dengage'", "'DengageGeofence'"));
    }
    if (contents !== original) fs.writeFileSync(podfile, contents);

    const installed = /DengageGeofence/.test(read(path.join(iosDir, 'Podfile.lock')));
    if (installed === enabled) return;
    try {
        execFileSync('pod', ['install'], { cwd: iosDir, stdio: 'inherit' });
    } catch (e) {
        console.warn('[cordova-plugin-dengage] Run "pod install" in platforms/ios to apply the geofence setting');
    }
};
