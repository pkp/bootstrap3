{**
 * templates/frontend/objects/article_details.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Article which displays all details about the article.
 *  Expected to be primary object on the page.
 *
 * @uses $article Submission This article
 * @uses $issue Issue The issue this article is assigned to
 * @uses $section Section The journal section this article is assigned to
 * @uses $keywords array List of keywords assigned to this article
 * @uses $pubIdPlugins Array of pubId plugins which this article may be assigned
 *
 * @hook Templates::Article::Main []
 * @hook Templates::Article::Details []
 * @hook Templates::Article::Details::Reference []
 *}
<article class="article-details">

	{* Indicate if this is only a preview *}
	{if $publication->getData('status') !== PKP\submission\PKPSubmission::STATUS_PUBLISHED}
		<div class="alert alert-warning" role="alert">
			{capture assign="submissionUrl"}{url page="dashboard" op="editorial" workflowSubmissionId=$article->getId()}{/capture}
			{translate key="submission.viewingPreview" url=$submissionUrl}
		</div>
	{* Notification that this is an old version *}
	{elseif $currentPublication->getId() !== $publication->getId()}
		<div class="alert alert-warning" role="alert">
			{capture assign="latestVersionUrl"}{url page="article" op="view" path=$article->getBestId()}{/capture}
			{translate key="submission.outdatedVersion"
				datePublished=$publication->getData('datePublished')|date_format:$dateFormatShort
				urlRecentVersion=$latestVersionUrl|escape
			}
		</div>
	{/if}

	<header>
		<h1 class="page-header">
			{$publication->getLocalizedTitle(null, 'html')|strip_unsafe_html}
			{if $publication->getLocalizedData('subtitle')}
				<small>
					{$publication->getLocalizedSubTitle(null, 'html')|strip_unsafe_html}
				</small>
			{/if}
		</h1>
	</header>

	<div class="row">

		<section class="article-sidebar col-md-4">

			{* Screen-reader heading for easier navigation jumps *}
			<h2 class="sr-only">{translate key="plugins.themes.bootstrap3.article.sidebar"}</h2>

			{* Article/Issue cover image *}
			{if $publication->getLocalizedData('coverImage') || ($issue && $issue->getLocalizedCoverImage())}
				<div class="cover-image">
					{if $publication->getLocalizedData('coverImage')}
						{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
						<img
							class="img-responsive"
							src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}"
							alt="{$coverImage.altText|escape|default:''}"
						>
					{else}
						<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
							<img
								class="img-responsive"
								src="{$issue->getLocalizedCoverImageUrl()|escape}"
								alt="{$issue->getLocalizedCoverImageAltText()|escape|default:''}"
							>
						</a>
					{/if}
				</div>
			{/if}

			{* Article Galleys *}
			{if $primaryGalleys || $supplementaryGalleys || $jatsDownloadUrl}
				<div class="download">
					{if $primaryGalleys}
						{foreach from=$primaryGalleys item=galley}
							{include file="frontend/objects/galley_link.tpl" parent=$article purchaseFee=$currentJournal->getSetting('purchaseArticleFee') purchaseCurrency=$currentJournal->getSetting('currency')}
						{/foreach}
					{/if}
					{if $supplementaryGalleys}
						{foreach from=$supplementaryGalleys item=galley}
							{include file="frontend/objects/galley_link.tpl" parent=$article isSupplementary="1"}
						{/foreach}
					{/if}
					{* JATS XML Link *}
					{if $jatsDownloadUrl}
						<a class="galley-link btn btn-default xml" role="button" href="{$jatsDownloadUrl|escape}">
							{translate key="publication.jats.download"}
						</a>
					{/if}
				</div>
			{/if}

			<div class="list-group">

				{* Published date *}
				{if $publication->getData('datePublished')}
					<div class="list-group-item date-published">
						{capture assign=translatedDatePublished}{translate key="submissions.published"}{/capture}
						<strong>{translate key="semicolon" label=$translatedDatePublished}</strong>
						{$firstPublication->getData('datePublished')|date_format:$dateFormatShort}
					</div>
					{* If this is an updated version *}
					{if $firstPublication->getID() !== $publication->getId()}
						<div class="list-group-item date-updated">
							{capture assign=translatedUpdated}{translate key="common.updated"}{/capture}
							<strong>{translate key="semicolon" label=$translatedUpdated}</strong>
							{$publication->getData('datePublished')|date_format:$dateFormatShort}
						</div>
					{/if}
					{* Versions *}
					{if count($article->getPublishedPublications()) > 1}
						<div class="list-group-item versions">
							<strong>{capture assign=translatedVersions}{translate key="submission.versions"}{/capture}
							{translate key="semicolon" label=$translatedVersions}</strong>
							{foreach from=array_reverse($article->getPublishedPublications()) item=iPublication}
								{capture assign="name"}{translate key="submission.versionIdentity" datePublished=$iPublication->getData('datePublished')|date_format:$dateFormatShort version=$iPublication->getData('versionString')}{/capture}
								<div>
									{if $iPublication->getId() === $publication->getId()}
										{$name}
									{elseif $iPublication->getId() === $currentPublication->getId()}
										<a href="{url page="article" op="view" path=$article->getBestId()}">{$name}</a>
									{else}
										<a href="{url page="article" op="view" path=$article->getBestId()|to_array:"version":$iPublication->getId()}">{$name}</a>
									{/if}
								</div>
							{/foreach}
						</div>
					{/if}
				{/if}

				{* Issue article appears in *}
				{if $issue}
					<div class="list-group-item issue">
						{capture assign=translatedIssue}{translate key="issue.issue"}{/capture}
						<strong>{translate key="semicolon" label=$translatedIssue}</strong>
						<a class="title" href="{url|escape page="issue" op="view" path=$issue->getBestIssueId($currentJournal)}">
							{$issue->getIssueIdentification()|escape}
						</a>
					</div>
				{/if}

				{if $section}
					<div class="list-group-item section">
						{capture assign=translatedSection}{translate key="section.section"}{/capture}
						<strong>{translate key="semicolon" label=$translatedSection}</strong>
						{$section->getLocalizedTitle()|escape}
					</div>
				{/if}

				{* Categories article appears in *}
				{if $categories}
					<div class="list-group-item categories">
						{capture assign=translatedCategories}{translate key="category.category"}{/capture}
						<strong>{translate key="semicolon" label=$translatedCategories}</strong>
						{foreach from=$categories item=category}
							<div><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}">{$category->getLocalizedTitle()|escape}</a></div>
						{/foreach}
					</div>
				{/if}

				{* Article number *}
				{if $publication->getData('articleNumber')}
					<div class="list-group-item article-number">
						{capture assign=translatedArticleNumber}{translate key="submission.articleNumber"}{/capture}
						<strong>{translate key="semicolon" label=$translatedArticleNumber}</strong>
						{$publication->getData('articleNumber')|escape}
					</div>
				{/if}

				{* DOI *}
				{assign var=doiObject value=$article->getCurrentPublication()->getData('doiObject')}
				{if $doiObject}
					{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
					<div class="list-group-item doi">
						{capture assign=translatedDoi}{translate key="doi.readerDisplayName"}{/capture}
						<strong>{translate key="semicolon" label=$translatedDoi}</strong>
						<a href="{$doiUrl}">
							{$doiUrl}
						</a>
					</div>
				{/if}

				{* Keywords *}
				{if !empty($publication->getLocalizedData('keywords'))}
					<div class="list-group-item keywords">
						<strong>{capture assign=translatedKeywords}{translate key="article.subject"}{/capture}
						{translate key="semicolon" label=$translatedKeywords}</strong>
						<div class="">
							<span class="value">
								{foreach name="keywords" from=$publication->getLocalizedData('keywords') item="keyword"}
									{$keyword.name|escape}{if !$smarty.foreach.keywords.last}{translate key="common.commaListSeparator"}{/if}
								{/foreach}
							</span>
						</div>
					</div>
				{/if}
			</div>

		</section><!-- .article-sidebar -->

		<div class="col-md-8">
			<section class="article-main">

				{* Screen-reader heading for easier navigation jumps *}
				<h2 class="sr-only">{translate key="plugins.themes.bootstrap3.article.main"}</h2>

				{if $publication->getData('authors')}
					<div class="authors">
						{foreach from=$publication->getData('authors') item=author}
							<div class="author">
								<strong>{$author->getFullName()|escape}</strong>
								{if count($author->getAffiliations()) > 0}
									<div class="article-author-affiliation">
										{assign var="renderedAffiliation" value=false}
										{foreach from=$author->getAffiliations() item="affiliation"}
											{if $affiliation->getLocalizedName() || $affiliation->getRor()}
												{if $renderedAffiliation}{translate key="common.commaListSeparator"}{/if}
												{if $affiliation->getLocalizedName()}
													{$affiliation->getLocalizedName()|escape}
												{/if}
												{if $affiliation->getRor()}
													<a href="{$affiliation->getRor()|escape}">{$rorIdIcon|trim}</a>
												{/if}
												{assign var="renderedAffiliation" value=true}
											{/if}
										{/foreach}
									</div>
								{/if}
								{if $author->getLocalizedContributorRoleNames()}
									<div class="contributor_roles">
										{foreach $author->getLocalizedContributorRoleNames() as $contributorRoleName}
											{strip}
											<span class="value">
												{$contributorRoleName|escape}
											</span>
											{if !$contributorRoleName@last}{translate key="common.commaListSeparator"}{/if}
											{/strip}
										{/foreach}
									</div>
								{/if}
								{if $author->getData('creditRoles')->isNotEmpty()}
									<div class="credit_roles">
										{foreach $author->getData('creditRoles') as $credit}
											{strip}
											<span class="value">
												{$creditRoleTerms.roles[$credit.role]|escape}
												{if $creditRoleTerms.degrees[$credit.degree]}
													&nbsp;({$creditRoleTerms.degrees[$credit.degree]|escape})
												{/if}
											</span>
											{if !$credit@last}{translate key="common.commaListSeparator"}{/if}
											{/strip}
										{/foreach}
									</div>
								{/if}
								{if $author->getData('orcid')}
									<div class="orcid">
										{if $author->hasVerifiedOrcid()}
											{$orcidIcon}
										{else}
											{$orcidUnauthenticatedIcon}
										{/if}
										<a href="{$author->getData('orcid')|escape}" target="_blank">
											{$author->getOrcidDisplayValue()|escape}
										</a>
									</div>
								{/if}
							</div>
						{/foreach}
					</div>
				{/if}

				{* Article abstract *}
				{if $publication->getLocalizedData('abstract')}
					<div class="article-summary" id="summary">
						<h2>{translate key="article.abstract"}</h2>
						<div class="article-abstract">
							{$publication->getLocalizedData('abstract')|strip_unsafe_html|nl2br}
						</div>
					</div>
				{/if}

				{* Plain language summary *}
				{if $publication->getLocalizedData('plainLanguageSummary')}
					<div class="article-plain-language-summary">
						<h2>{translate key="submission.plainLanguageSummary"}</h2>
						<div class="article-plain-language-summary-content">
							{$publication->getLocalizedData('plainLanguageSummary')|strip_unsafe_html}
						</div>
					</div>
				{/if}

				{call_hook name="Templates::Article::Main"}

				{* Usage statistics chart*}
				{if $activeTheme->getOption('displayStats') != 'none'}
					{$activeTheme->displayUsageStatsGraph($article->getId())}
					<section class="item downloads_chart">
						<h2 class="label">
							{translate key="plugins.themes.bootstrap3.displayStats.downloads"}
						</h2>
						<div class="value">
							<canvas class="usageStatsGraph" data-object-type="Submission" data-object-id="{$article->getId()|escape}"></canvas>
							<div class="usageStatsUnavailable" data-object-type="Submission" data-object-id="{$article->getId()|escape}">
								{translate key="plugins.themes.bootstrap3.displayStats.noStats"}
							</div>
						</div>
					</section>
				{/if}

			</section><!-- .article-main -->

			<section class="article-more-details">

				{* Screen-reader heading for easier navigation jumps *}
				<h2 class="sr-only">{translate key="plugins.themes.bootstrap3.article.details"}</h2>

				{* PubIds (requires plugins) *}
				{foreach from=$pubIdPlugins item=pubIdPlugin}
					{if $pubIdPlugin->getPubIdType() == 'doi'}
						{continue}
					{/if}
					{assign var=pubId value=$publication->getStoredPubId($pubIdPlugin->getPubIdType())}
					{if $pubId}
						<div class="panel panel-default pub_ids">
							<div class="panel-heading">
								<h2 class="panel-title">
									{$pubIdPlugin->getPubIdDisplayType()|escape}
								</h2>
							</div>
							<div class="panel-body">
								{if $pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
									<a id="pub-id::{$pubIdPlugin->getPubIdType()|escape}" href="{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}">
										{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
									</a>
								{else}
									{$pubId|escape}
								{/if}
							</div>
						</div>
					{/if}
				{/foreach}

				{* Data Availability Statement *}
				{if $publication->getLocalizedData('dataAvailability')}
					<div class="panel panel-default dataAvailability" id="data-availability-statement">
						<div class="panel-heading">
							<h2 class="panel-title">
								{translate key="submission.dataAvailability"}
							</h2>
						</div>
						<div class="panel-body">
							{$publication->getLocalizedData('dataAvailability')|strip_unsafe_html}
						</div>
					</div>
				{/if}

				{* Funding Statement *}
				{if $publication->getLocalizedData('fundingStatement')}
					<div class="panel panel-default fundingStatement" id="funding-statement">
						<div class="panel-heading">
							<h2 class="panel-title">
								{translate key="submission.fundingStatement"}
							</h2>
						</div>
						<div class="panel-body">
							{$publication->getLocalizedData('fundingStatement')|strip_unsafe_html}
						</div>
					</div>
				{/if}

				{* Funders *}
				{if $article->getData('funders')->isNotEmpty()}
					<div class="panel panel-default funders" id="funding-data">
						<div class="panel-heading">
							<h2 class="panel-title">
								{translate key="submission.funders"}
							</h2>
						</div>
						<div class="panel-body">
							<ul>
								{foreach from=$article->getData('funders') item=funder}
									<li>
										<span class="funder">
											{$funder->getLocalizedData('name')|escape}
											{if $funder->ror}<a href="{$funder->ror|escape}">{$rorIdIcon|trim}</a>{/if}
										</span>
										{if $funder->grants}
											<ul>
												{foreach from=$funder->grants item=grant}
													<li>
														{if $grant.grantName}<span>{$grant.grantName|escape}</span><br />{/if}
														{if $grant.grantNumber}<span>{translate key="submission.funders.funder.grant.number"} {$grant.grantNumber|escape}</span><br />{/if}
														{if $grant.grantDoi}<span>{translate key="submission.funders.funder.grant.doi"} <a href="https://doi.org/{$grant.grantDoi|escape}">https://doi.org/{$grant.grantDoi|escape}</a></span>{/if}
													</li>
												{/foreach}
											</ul>
										{/if}
									</li>
								{/foreach}
							</ul>
						</div>
					</div>
				{/if}

				{* Licensing info *}
				{if $currentContext->getLocalizedData('licenseTerms') || $publication->getData('licenseUrl')}
					<div class="panel panel-default copyright">
						<div class="panel-body">
							{if $publication->getData('licenseUrl')}
								{if $ccLicenseBadge}
									{if $publication->getLocalizedData('copyrightHolder')}
										<p>{translate|escape key="submission.copyrightStatement" copyrightHolder=$publication->getLocalizedData('copyrightHolder') copyrightYear=$publication->getData('copyrightYear')}</p>
									{/if}
									{$ccLicenseBadge}
								{else}
									<a href="{$publication->getData('licenseUrl')|escape}" class="copyright">
										{if $publication->getLocalizedData('copyrightHolder')}
											{translate|escape key="submission.copyrightStatement" copyrightHolder=$publication->getLocalizedData('copyrightHolder') copyrightYear=$publication->getData('copyrightYear')}
										{else}
											{translate key="submission.license"}
										{/if}
									</a>
								{/if}
							{/if}
							{$currentContext->getLocalizedData('licenseTerms')}
						</div>
					</div>
				{/if}

				{* Author biographies *}
				{assign var="hasBiographies" value=0}
				{foreach from=$publication->getData('authors') item=author}
					{if $author->getLocalizedBiography()}
						{assign var="hasBiographies" value=$hasBiographies+1}
					{/if}
				{/foreach}
				{if $hasBiographies}
					<div class="panel panel-default author-bios">
						<div class="panel-heading">
							<h2 class="panel-title">
								{if $hasBiographies > 1}
									{translate key="submission.authorBiographies"}
								{else}
									{translate key="submission.authorBiography"}
								{/if}
							</h2>
						</div>
						<div class="panel-body">
							{foreach from=$publication->getData('authors') item=author}
								{if $author->getLocalizedBiography()}
									<div class="media biography">
										<div class="media-body">
											<h3 class="media-heading biography-author">
												{if $author->getLocalizedAffiliationNamesAsString()}
													{capture assign="authorName"}{$author->getFullName()|escape}{/capture}
													{capture assign="authorAffiliations"}<span class="affiliation">{$author->getLocalizedAffiliationNamesAsString(null, ', ')|escape}</span>{/capture}
													{translate key="submission.authorWithAffiliation" name=$authorName affiliation=$authorAffiliations}
												{else}
													{$author->getFullName()|escape}
												{/if}
											</h3>
											{$author->getLocalizedBiography()|strip_unsafe_html}
										</div>
									</div>
								{/if}
							{/foreach}
						</div>
					</div>
				{/if}

				{call_hook name="Templates::Article::Details"}

				{* References *}
				{if count($parsedCitations) || (string) $publication->getData('citationsRaw')}
					<div class="article-references">
						<h2>{translate key="submission.citations"}</h2>
						<div class="article-references-content">
							{if count($parsedCitations)}
								{foreach from=$parsedCitations item="parsedCitation"}
									<p>{$parsedCitation->getRawCitationWithLinks()|strip_unsafe_html} {call_hook name="Templates::Article::Details::Reference" citation=$parsedCitation}</p>
								{/foreach}
							{else}
								{$publication->getData('citationsRaw')|escape|nl2br}
							{/if}
						</div>
					</div>
				{/if}

				{* Public comments *}
				{if $enablePublicComments}
					<div class="article-comments" id="public-comments" data-vue-root>
						<h2>{translate key="manager.userComment.comments"}</h2>
						<pkp-comments v-bind='{$userCommentsInitConfig|json_encode}'></pkp-comments>
					</div>
				{/if}

			</section><!-- .article-details -->
		</div><!-- .col-md-8 -->
	</div><!-- .row -->

</article>
