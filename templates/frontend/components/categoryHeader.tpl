{**
 * templates/frontend/components/categoryHeader.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Links to the journal's top-level categories, for the homepage
 *
 * @uses $categories Collection Categories in this journal
 *}
<nav class="categories-header" aria-label="{translate key="navigation.categories"}">
	<ul class="list-inline">
		{foreach from=$categories item=category}
			{if !$category->getParentId()}
				<li>
					<a class="btn btn-default" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}">
						{$category->getLocalizedTitle()|escape}
					</a>
				</li>
			{/if}
		{/foreach}
	</ul>
</nav>
