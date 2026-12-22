{**
 * templates/frontend/components/navigationMenu.tpl
 *
 * Copyright (c) 2014-2023 Simon Fraser University
 * Copyright (c) 2003-2023 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Primary navigation menu list for OJS
 *
 * @uses navigationMenu array Hierarchical array of navigation menu item assignments
 * @uses id string Element ID to assign the outer <ul>
 * @uses ulClass string Class name(s) to assign the outer <ul>
 * @uses liClass string Class name(s) to assign all <li> elements
 *}

{if $navigationMenu}
	<ul id="{$id|escape}" class="{$ulClass|escape}">
		{foreach key=field item=navigationMenuItemAssignment from=$navigationMenu->menuTree}
			{if !$navigationMenuItemAssignment->navigationMenuItem->getIsDisplayed()}
				{continue}
			{/if}
			{assign var=navigationMenuItemUrl value=$navigationMenuItemAssignment->navigationMenuItem->getUrl()}
			{assign var=navigationMenuItemPath value=$navigationMenuItemUrl|regex_replace:"/[\?#].*$/":""}
			{assign var="hasChildren" value=false}
			{if !empty($navigationMenuItemAssignment->children)}
				{assign var="hasChildren" value=true}
			{/if}
			<li class="{$liClass|escape} menu-item-{$navigationMenuItemAssignment->getMenuItemId()}{if $hasChildren} dropdown{/if}">
				<a href="{$navigationMenuItemUrl|escape}"{if $navigationMenuItemPath == $navigationMenuCurrentUrl} aria-current="page"{/if}{if $hasChildren} class="dropdown-toggle" data-toggle="dropdown" role="button" aria-haspopup="true" aria-expanded="false"{/if}>
					{$navigationMenuItemAssignment->navigationMenuItem->getLocalizedTitle()|escape}
					{if $hasChildren}
						<span class="caret"></span>
					{/if}
				</a>
				{if !empty($navigationMenuItemAssignment->children)}
					<ul class="dropdown-menu {if $id === 'navigationUser'}dropdown-menu-right{/if}">
						{foreach key=childField item=childNavigationMenuItemAssignment from=$navigationMenuItemAssignment->children}
							{if $childNavigationMenuItemAssignment->navigationMenuItem->getIsDisplayed()}
								{assign var=childNavigationMenuItemUrl value=$childNavigationMenuItemAssignment->navigationMenuItem->getUrl()}
								{assign var=childNavigationMenuItemPath value=$childNavigationMenuItemUrl|regex_replace:"/[\?#].*$/":""}
								<li class="{$liClass|escape} menu-item-{$childNavigationMenuItemAssignment->getMenuItemId()}">
									<a href="{$childNavigationMenuItemUrl|escape}"{if $childNavigationMenuItemPath == $navigationMenuCurrentUrl} aria-current="page"{/if}>
										{$childNavigationMenuItemAssignment->navigationMenuItem->getLocalizedTitle()|escape}
									</a>
								</li>
							{/if}
						{/foreach}
					</ul>
				{/if}
			</li>
		{/foreach}
	</ul>
{/if}
