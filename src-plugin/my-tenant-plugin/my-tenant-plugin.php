<?php
/**
 * Plugin Name: My final Tenant Plugin
 * Description: A sample commit after the change  deployed via our local CI/CD pipeline.
 * Version: 10.0.0
 * Author: CI/CD Pipeline
 */

if (!defined('ABSPATH')) {
  exit; // Exit if accessed directly
}

function my_tenant_plugin_admin_notice()
{
  echo '<div class="notice notice-success is-dismissible">
            <p><strong>My Tenant Plugin (v1.0.3)</strong> - Successfully deployed via GitHub Actions Emulator commit!</p>
          </div>';
}
add_action('admin_notices', 'my_tenant_plugin_admin_notice');
