<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:encoder="xalan://java.net.URLEncoder"
                xmlns:i18n="xalan://org.mycore.services.i18n.MCRTranslation"
                xmlns:mcrxsl="xalan://org.mycore.common.xml.MCRXMLFunctions"
                xmlns:repclass="xalan://de.gbv.reposis.classification.ReposisClassificationFunctions"
                xmlns:xalan="http://xml.apache.org/xalan"
                xmlns:fn="http://www.w3.org/2005/xpath-functions"
                xmlns:str="http://exslt.org/strings"
                xmlns:exslt="http://exslt.org/common"
                exclude-result-prefixes="i18n mcrxsl repclass encoder xalan fn str exslt">

  <!-- REP-1118 changed from MIR: added xmlns:repclass and repclass to exclude-result-prefixes -->

  <xsl:param name="CurrentLang"/>
  <xsl:param name="RequestURL"/>

  <!-- changed from MIR: added xmlns:exslt, CurrentUser and xslInclude:facets for custom facets -->
  <xsl:param name="CurrentUser"/>

  <xsl:include href="xslInclude:facets"/>

  <xsl:variable name="facetProperties" select="document(concat('property:','MIR.Response.Facet.*'))"/>

  <!-- changed from MIR: visibility check moved from template facets, added MIR.Response.Facet.*.User,
       role names are trimmed -->
  <xsl:template name="isFacetVisible">
    <xsl:param name="facet_name"/>

    <xsl:variable name="enabledProperty">
      <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.Enabled')]"/>
    </xsl:variable>
    <xsl:variable name="isEnabled" select="$enabledProperty!='false'"/>

    <xsl:variable name="rolesProperty">
      <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.Roles')]"/>
    </xsl:variable>
    <xsl:variable name="hasRole" select="string-length($rolesProperty)=0 or count(str:tokenize($rolesProperty,',')[mcrxsl:isCurrentUserInRole(normalize-space(.))])!=0"/>

    <xsl:variable name="userProperty">
      <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.User')]"/>
    </xsl:variable>
    <xsl:variable name="hasUser" select="string-length($userProperty)=0 or count(str:tokenize($userProperty,',')[normalize-space(.)=$CurrentUser])!=0"/>

    <xsl:value-of select="$isEnabled and $hasRole and $hasUser"/>
  </xsl:template>

  <!-- changed from MIR: added MIR.Response.Facet.*.Value.*.Roles -->
  <xsl:template name="isFacetValueVisible">
    <xsl:param name="facet_name"/>
    <xsl:param name="value"/>

    <xsl:variable name="rolesProperty">
      <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.Value.', $value, '.Roles')]"/>
    </xsl:variable>

    <xsl:value-of select="string-length($rolesProperty)=0 or count(str:tokenize($rolesProperty,',')[mcrxsl:isCurrentUserInRole(normalize-space(.))])!=0"/>
  </xsl:template>

  <xsl:template name="facets">
    <!-- changed from MIR: render custom facets listed in MIR.Response.Facet.Custom.First -->
    <xsl:call-template name="customFacets">
      <xsl:with-param name="property" select="'MIR.Response.Facet.Custom.First'"/>
    </xsl:call-template>

    <xsl:for-each select="/response/lst[@name='facet_counts']/lst[@name='facet_fields']/*">
      <xsl:variable name="facet_name" select="self::node()/@name"/>

      <xsl:variable name="visible">
        <xsl:call-template name="isFacetVisible">
          <xsl:with-param name="facet_name" select="$facet_name"/>
        </xsl:call-template>
      </xsl:variable>

      <!-- changed from MIR: facet values hidden by MIR.Response.Facet.*.Value.*.Roles -->
      <xsl:variable name="visibleValuesResult">
        <xsl:if test="$visible='true'">
          <xsl:for-each select="int">
            <xsl:variable name="valueVisible">
              <xsl:call-template name="isFacetValueVisible">
                <xsl:with-param name="facet_name" select="$facet_name"/>
                <xsl:with-param name="value" select="@name"/>
              </xsl:call-template>
            </xsl:variable>
            <xsl:if test="$valueVisible='true'">
              <value name="{@name}"/>
            </xsl:if>
          </xsl:for-each>
        </xsl:if>
      </xsl:variable>
      <xsl:variable name="visibleValues" select="exslt:node-set($visibleValuesResult)/value"/>

      <xsl:if test="$visible='true' and $visibleValues">

        <xsl:variable name="classIdProperty">
          <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.ClassId')]"/>
        </xsl:variable>
        <xsl:variable name="classId">
          <xsl:choose>
            <xsl:when test="$classIdProperty!=''">
              <xsl:value-of select="$classIdProperty"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="$facet_name"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>

        <xsl:variable name="categoryClassValuesProperty">
          <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.CategoryClassValues')]"/>
        </xsl:variable>
        <xsl:variable name="categoryClassValues">
          <xsl:choose>
            <xsl:when test="$categoryClassValuesProperty!=''">
              <xsl:value-of select="$categoryClassValuesProperty"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="'false'"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>

        <xsl:variable name="parameterValuesProperty">
          <xsl:value-of select="$facetProperties/properties/entry[@key=concat('MIR.Response.Facet.', $facet_name, '.ParameterValues')]"/>
        </xsl:variable>
        <xsl:variable name="parameterValues">
          <xsl:choose>
            <xsl:when test="$parameterValuesProperty!=''">
              <xsl:value-of select="$parameterValuesProperty"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:value-of select="'false'"/>
            </xsl:otherwise>
          </xsl:choose>
        </xsl:variable>

        <!-- name of facet -->
        <div class="card {$facet_name}">
          <div class="card-header" data-mcr-toggle="collapse-next">
            <h3 class="card-title">
              <xsl:choose>
                <xsl:when test="i18n:exists(concat('mir.response.facet.', $facet_name, '.title'))">
                  <xsl:value-of select="i18n:translate(concat('mir.response.facet.', $facet_name, '.title'))"/>
                </xsl:when>
                <xsl:otherwise>
                  <xsl:variable name="classification" select="document(concat('notnull:classification:metadata:0:children:', $classId))"/>
                  <xsl:choose>
                    <xsl:when test="not($classification/null)">
                      <xsl:variable name="label" select="$classification/mycoreclass/label[@xml:lang=$CurrentLang]/@text"/>
                      <xsl:choose>
                        <xsl:when test="string-length($label) &gt; 0">
                          <xsl:value-of select="$label"/>
                        </xsl:when>
                        <xsl:otherwise>
                          <xsl:value-of select="$facet_name"/>
                        </xsl:otherwise>
                      </xsl:choose>
                    </xsl:when>
                    <xsl:otherwise>
                      <xsl:value-of select="$facet_name"/>
                    </xsl:otherwise>
                  </xsl:choose>
                </xsl:otherwise>
              </xsl:choose>
            </h3>
          </div>

          <!-- facet values -->
          <div class="card-body collapse show">
            <ul class="filter">
              <xsl:apply-templates select="/response/lst[@name='facet_counts']/lst[@name='facet_fields']">
                <xsl:with-param name="facet_name" select="$facet_name"/>
                <xsl:with-param name="classId" select="$classId"/>
                <xsl:with-param name="categoryClassValues" select="$categoryClassValues='true'"/>
                <xsl:with-param name="parameterValues" select="$parameterValues='true'"/>
                <xsl:with-param name="visibleValues" select="$visibleValues"/>
              </xsl:apply-templates>
            </ul>
          </div>
        </div>
      </xsl:if>
    </xsl:for-each>

    <!-- changed from MIR: render custom facets listed in MIR.Response.Facet.Custom -->
    <xsl:call-template name="customFacets">
      <xsl:with-param name="property" select="'MIR.Response.Facet.Custom'"/>
      <xsl:with-param name="excludeProperty" select="'MIR.Response.Facet.Custom.First'"/>
    </xsl:call-template>
  </xsl:template>

  <!-- changed from MIR: custom facets -->
  <xsl:template name="customFacets">
    <xsl:param name="property"/>
    <xsl:param name="excludeProperty"/>

    <xsl:variable name="response" select="/response"/>

    <xsl:variable name="customProperty">
      <xsl:value-of select="$facetProperties/properties/entry[@key=$property]"/>
    </xsl:variable>

    <xsl:variable name="customFacets">
      <xsl:for-each select="str:tokenize($customProperty, ',')">
        <facet name="{normalize-space(.)}"/>
      </xsl:for-each>
    </xsl:variable>

    <xsl:variable name="excludedFacets">
      <xsl:value-of select="concat(',', translate($facetProperties/properties/entry[@key=$excludeProperty], ' ', ''), ',')"/>
    </xsl:variable>

    <xsl:for-each select="exslt:node-set($customFacets)/facet[string-length(@name) &gt; 0]
      [not(@name = preceding-sibling::facet/@name)][not(contains($excludedFacets, concat(',', @name, ',')))]">
      <xsl:variable name="visible">
        <xsl:call-template name="isFacetVisible">
          <xsl:with-param name="facet_name" select="@name"/>
        </xsl:call-template>
      </xsl:variable>
      <xsl:if test="$visible='true'">
        <xsl:apply-templates select="." mode="custom-facet">
          <xsl:with-param name="response" select="$response"/>
        </xsl:apply-templates>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <!-- changed from MIR: custom facets without template render nothing -->
  <xsl:template match="facet" mode="custom-facet" priority="-1"/>

  <xsl:template match="/response/lst[@name='facet_counts']/lst[@name='facet_fields']">
    <xsl:param name="facet_name"/>
    <xsl:param name="classId" select="$facet_name"/>
    <xsl:param name="categoryClassValues" select="false()"/>
    <xsl:param name="parameterValues" select="false()"/>
    <xsl:param name="visibleValues" select="lst[@name=$facet_name]/int"/>

    <xsl:for-each select="lst[@name=$facet_name]/int[@name=$visibleValues/@name]">
      <xsl:variable name="fqValue">
        <xsl:choose>
          <xsl:when test="$categoryClassValues = true()">
            <xsl:value-of
              select="concat('category.top',':',substring-before(@name,':'),'%5C:',substring-after(@name,':'))"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat($facet_name,':',@name)"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>

      <xsl:variable name="fqResponseValue">
        <xsl:choose>
          <xsl:when test="$categoryClassValues = true()">
            <xsl:value-of
              select="concat('category.top',':',substring-before(@name,':'),'\:',substring-after(@name,':'))"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat($facet_name,':',@name)"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:variable name="fqFragment" select="concat('fq=',$fqValue)"/>
      <xsl:variable name="fqFragmentEncoded" select="concat('fq=',encoder:encode($fqResponseValue, 'UTF-8'))"/>
      <xsl:variable name="queryWithoutStart" select="mcrxsl:regexp($RequestURL, '(&amp;|%26)(start=)[0-9]*', '')"/>

      <xsl:variable name="queryURL">
        <xsl:choose>
          <xsl:when test="contains($queryWithoutStart, $fqFragment)">
            <xsl:choose>
              <xsl:when test="not(substring-after($queryWithoutStart, $fqFragment))">
                <!-- last parameter -->
                <xsl:value-of
                  select="substring($queryWithoutStart, 1, string-length($queryWithoutStart) - string-length($fqFragment) - 1)"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of
                  select="concat(substring-before($queryWithoutStart, $fqFragment), substring-after($queryWithoutStart, concat($fqFragment,'&amp;')))"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:when>
          <xsl:when test="contains($queryWithoutStart, $fqFragmentEncoded)">
            <xsl:choose>
              <xsl:when test="not(substring-after($queryWithoutStart, $fqFragmentEncoded))">
                <!-- last parameter -->
                <xsl:value-of
                  select="substring($queryWithoutStart, 1, string-length($queryWithoutStart) - string-length($fqFragmentEncoded) - 1)"/>
              </xsl:when>
              <xsl:otherwise>
                <xsl:value-of
                  select="concat(substring-before($queryWithoutStart, $fqFragmentEncoded), substring-after($queryWithoutStart, concat($fqFragmentEncoded,'&amp;')))"/>
              </xsl:otherwise>
            </xsl:choose>
          </xsl:when>
          <xsl:when test="not(contains($queryWithoutStart, '?'))">
            <xsl:value-of select="concat($queryWithoutStart, '?', $fqFragment)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat($queryWithoutStart, '&amp;', $fqFragment)"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:variable>

      <li data-fq="{$fqResponseValue}">
        <div class="form-check" onclick="location.href='{$queryURL}';">
          <input type="checkbox" class="form-check-input">
            <xsl:if test="
              /response/lst[@name='responseHeader']/lst[@name='params']/str[@name='fq' and text() = $fqResponseValue] |
              /response/lst[@name='responseHeader']/lst[@name='params']/arr[@name='fq']/str[text() = $fqResponseValue]">
              <xsl:attribute name="checked">true</xsl:attribute>
            </xsl:if>
          </input>

          <label class="form-check-label form-label">
            <span class="title">
              <xsl:call-template name="label">
                <xsl:with-param name="parameterValues" select="$parameterValues"/>
                <xsl:with-param name="categoryClassValues" select="$categoryClassValues"/>
                <xsl:with-param name="classId" select="$classId"/>
                <xsl:with-param name="facet_name" select="$facet_name"/>
              </xsl:call-template>
            </span>
            <span class="hits">
              <xsl:value-of select="."/>
            </span>
          </label>
        </div>
      </li>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="label">
    <xsl:param name="parameterValues"/>
    <xsl:param name="categoryClassValues"/>
    <xsl:param name="classId"/>
    <xsl:param name="facet_name"/>
    <xsl:choose>
      <xsl:when test="$parameterValues">
        <xsl:variable name="encodedParameterValue">
          <xsl:call-template name="UrlGetParam">
            <xsl:with-param name="url" select="$RequestURL" />
            <xsl:with-param name="par" select="concat('facet.label.',@name)" />
          </xsl:call-template>
        </xsl:variable>
        <xsl:variable name="parameterValue" xmlns:decoder="xalan://java.net.URLDecoder" select="decoder:decode($encodedParameterValue, 'UTF-8')"/>
        <xsl:choose>
          <xsl:when test="string-length($parameterValue)!=0">
            <xsl:value-of select="$parameterValue"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="label">
              <xsl:with-param name="parameterValues" select="false()"/>
              <xsl:with-param name="categoryClassValues" select="$categoryClassValues"/>
              <xsl:with-param name="classId" select="$classId"/>
              <xsl:with-param name="facet_name" select="$facet_name"/>
            </xsl:call-template>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <!-- REP-1118 changed from MIR, original:
      <xsl:when
          test="$categoryClassValues = true() and mcrxsl:isCategoryID(substring-before(@name, ':'), substring-after(@name, ':'))">
        <xsl:value-of
            select="mcrxsl:getDisplayName(substring-before(@name, ':'), substring-after(@name, ':'))"/>
      </xsl:when>
      <xsl:when test="mcrxsl:isCategoryID($classId, @name)">
        <xsl:value-of select="mcrxsl:getDisplayName($classId, @name)"/>
      </xsl:when>
      -->
      <xsl:when
          test="$categoryClassValues = true() and repclass:isCategoryID(substring-before(@name, ':'), substring-after(@name, ':'))">
        <xsl:value-of
            select="repclass:getDisplayName(substring-before(@name, ':'), substring-after(@name, ':'))"/>
      </xsl:when>
      <xsl:when test="repclass:isCategoryID($classId, @name)">
        <xsl:value-of select="repclass:getDisplayName($classId, @name)"/>
      </xsl:when>
      <xsl:when test="i18n:exists(concat('mir.response.facet.' ,$facet_name, '.value.', @name))">
        <xsl:value-of select="i18n:translate(concat('mir.response.facet.' ,$facet_name, '.value.', @name))"
                      disable-output-escaping="yes"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="@name"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
