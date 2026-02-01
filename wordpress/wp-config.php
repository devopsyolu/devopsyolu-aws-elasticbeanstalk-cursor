<?php
/**
 * WordPress Configuration File
 * 
 * This file is used for local development.
 * For AWS Elastic Beanstalk, wp-config.php is generated automatically
 * from environment variables via .ebextensions/02-wp-config.config
 * 
 * Copy this file and update with your local database settings.
 */

// Database settings - Update these for local development
define('DB_NAME', getenv('WORDPRESS_DB_NAME') ?: 'wordpress');
define('DB_USER', getenv('WORDPRESS_DB_USER') ?: 'wordpress');
define('DB_PASSWORD', getenv('WORDPRESS_DB_PASSWORD') ?: 'wordpress');
define('DB_HOST', getenv('WORDPRESS_DB_HOST') ?: 'db:3306');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

// WordPress table prefix
$table_prefix = 'wp_';

// Authentication keys and salts
// Generate these at: https://api.wordpress.org/secret-key/1.1/salt/
define('AUTH_KEY',         getenv('AUTH_KEY') ?: 'put your unique phrase here');
define('SECURE_AUTH_KEY',  getenv('SECURE_AUTH_KEY') ?: 'put your unique phrase here');
define('LOGGED_IN_KEY',    getenv('LOGGED_IN_KEY') ?: 'put your unique phrase here');
define('NONCE_KEY',        getenv('NONCE_KEY') ?: 'put your unique phrase here');
define('AUTH_SALT',        getenv('AUTH_SALT') ?: 'put your unique phrase here');
define('SECURE_AUTH_SALT', getenv('SECURE_AUTH_SALT') ?: 'put your unique phrase here');
define('LOGGED_IN_SALT',   getenv('LOGGED_IN_SALT') ?: 'put your unique phrase here');
define('NONCE_SALT',       getenv('NONCE_SALT') ?: 'put your unique phrase here');

// WordPress debugging (enable for local development)
define('WP_DEBUG', getenv('WORDPRESS_DEBUG') === '1' || getenv('WORDPRESS_DEBUG') === 'true');
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);

// WordPress URLs
define('WP_HOME', getenv('WP_HOME') ?: 'http://localhost:8080');
define('WP_SITEURL', getenv('WP_SITEURL') ?: 'http://localhost:8080');

// Security
define('DISALLOW_FILE_EDIT', false); // Allow file editing in local dev
define('FORCE_SSL_ADMIN', false);

// Memory limit
define('WP_MEMORY_LIMIT', '256M');

// Auto-updates
define('WP_AUTO_UPDATE_CORE', true);

// Filesystem
define('FS_METHOD', 'direct');

// That's all, stop editing!
require_once ABSPATH . 'wp-settings.php';
