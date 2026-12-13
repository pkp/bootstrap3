{**
 * templates/frontend/objects/latest_article.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief The journal's most recently published articles, for the homepage
 *
 * @uses $articles LengthAwarePaginator Published articles, newest first
 * @uses $heading string HTML heading element, default: h2
 *}
<section class="latest-articles">
	<header class="page-header">
		<{$heading|default:"h2"}>
			{translate key="submissions.published.latest"}
		</{$heading|default:"h2"}>
	</header>
	<div class="media-list">
		{foreach from=$articles item=article}
			{include file="frontend/objects/article_summary.tpl" heading="h3"}
		{/foreach}
	</div>
	<div class="cmp_pagination">
		{page_info iterator=$articles}
		{page_links iterator=$articles name="publishedPublications"}
	</div>
</section>
