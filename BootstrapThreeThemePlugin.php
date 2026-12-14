<?php

/**
 * @file plugins/themes/bootstrap3/BootstrapThreeThemePlugin.php
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @class BootstrapThreeThemePlugin
 * @brief Default theme
 */

namespace APP\plugins\themes\bootstrap3;

use APP\core\Application;
use APP\journal\enums\JournalContentOption;
use PKP\config\Config;
use PKP\facades\Locale;
use PKP\plugins\Hook;
use PKP\plugins\ThemePlugin;

class BootstrapThreeThemePlugin extends ThemePlugin {
	/** The Bootstrap colour schemes in styles/, by file name */
	public const BOOTSTRAP_THEMES = [
		'bootstrap3', 'cerulean', 'cleanblog', 'cosmo', 'cyborg', 'darkly',
		'flatly', 'journal', 'lumen', 'paper', 'readable', 'sandstone',
		'simplex', 'slate', 'spacelab', 'superhero', 'united', 'yeti',
	];

	/**
	 * Initialize the theme
	 *
	 * @return null
	 */
	public function init() {

		// Register option for bootstrap themes
		$this->addOption('bootstrapTheme', 'FieldOptions', [
			'type' => 'radio',
			'label' => __('plugins.themes.bootstrap3.options.bootstrapTheme.label'),
			'description' => __('plugins.themes.bootstrap3.options.bootstrapTheme.description'),
			'options' => array_map(fn ($theme) => [
				'value' => $theme,
				'label' => __('plugins.themes.bootstrap3.options.bootstrapTheme.' . $theme),
			], self::BOOTSTRAP_THEMES),
			'default' => 'bootstrap3',
		]);

		$this->addOption('journalContentOrganization', 'FieldOptions', [
			'label' => __('manager.setup.journalContentOrganization'),
			'description' => __('manager.setup.journalContentOrganization.description'),
			'options' => JournalContentOption::getOptions(),
			'default' => JournalContentOption::default(),
		]);

		// Add usage stats display options
		$this->addOption('displayStats', 'FieldOptions', [
			'type' => 'radio',
			'label' => __('plugins.themes.bootstrap3.option.displayStats.label'),
			'options' => [
				[
					'value' => 'none',
					'label' => __('plugins.themes.bootstrap3.option.displayStats.none'),
				],
				[
					'value' => 'bar',
					'label' => __('plugins.themes.bootstrap3.option.displayStats.bar'),
				],
				[
					'value' => 'line',
					'label' => __('plugins.themes.bootstrap3.option.displayStats.line'),
				],
			],
			'default' => 'none',
		]);

		// Determine the path to the glyphicons font in Bootstrap
		$iconFontPath = json_encode(Application::get()->getRequest()->getBaseUrl() . '/' . $this->getPluginPath() . '/bootstrap/fonts/');

		$bootstrapTheme = $this->getOption('bootstrapTheme');
		if (!in_array($bootstrapTheme, self::BOOTSTRAP_THEMES, true)) $bootstrapTheme = 'bootstrap3'; // pkp/pkp-lib#11974
		if ($bootstrapTheme === 'bootstrap3') {
			$this->addStyle('bootstrap', 'styles/bootstrap.less');
			$this->modifyStyle('bootstrap', ['addLessVariables' => '@icon-font-path:' . $iconFontPath . ';']);
		} else {
			$this->addStyle('bootstrapTheme-' . $bootstrapTheme, 'styles/' . $bootstrapTheme . '.less');
			$this->modifyStyle('bootstrapTheme-' . $bootstrapTheme, ['addLessVariables' => '@icon-font-path:' . $iconFontPath . ';']);
		}

		$locale = Locale::getLocale();
		$localeMetadata = Locale::getMetadata($locale);
		if ($localeMetadata->isRightToLeft()) {
			$this->addStyle('bootstrap-rtl', 'styles/bootstrap-rtl.min.css');
		}

		// Load jQuery from a CDN or, if CDNs are disabled, from a local copy.
		$min = Config::getVar('general', 'enable_minified') ? '.min' : '';
		$request = Application::get()->getRequest();
		// Use an empty `baseUrl` argument to prevent the theme from looking for
		// the files within the theme directory
		$jquery = $request->getBaseUrl() . '/js/build/jquery/jquery' . $min . '.js';
		$jqueryUI = $request->getBaseUrl() . '/js/build/jquery-ui/jquery-ui' . $min . '.js';
		$this->addScript('jQuery', $jquery, array('baseUrl' => ''));
		$this->addScript('jQueryUI', $jqueryUI, array('baseUrl' => ''));

		// Load Bootstrap
		$this->addScript('bootstrap', 'bootstrap/js/bootstrap.min.js');

		// Add navigation menu areas for this theme
		$this->addMenuArea(array('primary', 'user'));

		// Give the Vue components on the article page the theme's button and form styles
		Hook::add('TemplateManager::display', [$this, 'addVueComponentStyles']);
	}

	/** @see ThemePlugin::saveOption */
	public function saveOption($name, $value, $contextId = null) {
		// Validate the Bootstrap theme setting value.
		if ($name == 'bootstrapTheme' && !in_array($value, self::BOOTSTRAP_THEMES, true)) $value = null; // pkp/pkp-lib#11974

		parent::saveOption($name, $value, $contextId);
	}

	/**
	 * Get the display name of this plugin
	 * @return string
	 */
	function getDisplayName() {
		return __('plugins.themes.bootstrap3.name');
	}

	/**
	 * Get the description of this plugin
	 * @return string
	 */
	function getDescription() {
		return __('plugins.themes.bootstrap3.description');
	}

	/**
	 * Give the Vue components on the article page the theme's button and form styles
	 *
	 * @param string $hookName TemplateManager::display
	 * @param array $args [TemplateManager, string $template, ?string $output]
	 */
	public function addVueComponentStyles(string $hookName, array $args): bool {
		if ($args[1] === 'frontend/pages/article.tpl') {
			$args[0]->addVueComponentStyles([
				'PkpCommentsNewSubmit' => ['root' => 'btn btn-primary'],
				'PkpCommentsNewInput' => ['PkpTextarea' => ['element' => 'form-control']],
				'PkpCommentsLogInto' => ['root' => 'btn btn-primary'],
				'PkpCommentsShowMore' => ['root' => 'btn btn-default'],
				'PkpCommentReportDialogReasonInput' => ['PkpTextarea' => ['element' => 'form-control']],
				'PkpDialog' => ['PkpButton' => ['root' => 'btn btn-default']],
			]);
		}
		return Hook::CONTINUE;
	}
}
