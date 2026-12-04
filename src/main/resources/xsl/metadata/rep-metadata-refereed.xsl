<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:exslt="http://exslt.org/common"
  xmlns:i18n="xalan://org.mycore.services.i18n.MCRTranslation"
  xmlns:mcrxsl="xalan://org.mycore.common.xml.MCRXMLFunctions"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:str="http://exslt.org/strings"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="exslt i18n mcrxsl mods str">

  <xsl:import href="xslImport:modsmeta:metadata/rep-metadata-refereed.xsl" />
  <xsl:include href="resource:xsl/rep-refereed.xsl" />

  <xsl:param name="REP.Refereed.Roles" select="''" />

  <xsl:param name="REP.Refereed.Popover.Roles" select="'editor,admin'" />

  <xsl:param name="REP.Refereed.GenreClassId" select="'mir_genres'" />

  <xsl:variable name="refereed-mods" select="/mycoreobject/metadata/def.modsContainer/modsContainer/mods:mods" />

  <xsl:variable name="refereed-level-2" select="$refereed-mods/mods:relatedItem[@type='host' or @type='series']" />

  <xsl:variable name="refereed-level-3" select="$refereed-level-2/mods:relatedItem[@type='host' or @type='series']" />

  <xsl:variable name="refereed-level-4" select="$refereed-level-3/mods:relatedItem[@type='host' or @type='series']" />

  <xsl:variable name="refereed-result">
    <xsl:call-template name="get-refereed">
      <xsl:with-param name="mods" select="$refereed-mods" />
    </xsl:call-template>
  </xsl:variable>

  <xsl:variable name="refereed" select="exslt:node-set($refereed-result)/refereed" />

  <xsl:variable name="refereed-show" select="normalize-space($REP.Refereed.Roles) = ''
    or count(str:tokenize($REP.Refereed.Roles, ',')[mcrxsl:isCurrentUserInRole(normalize-space(.))]) &gt; 0" />

  <xsl:variable name="refereed-show-popover"
    select="count(str:tokenize($REP.Refereed.Popover.Roles, ',')[mcrxsl:isCurrentUserInRole(normalize-space(.))]) &gt; 0" />

  <xsl:template match="/">
    <xsl:choose>
      <xsl:when test="$refereed-show">
        <xsl:variable name="html">
          <xsl:apply-imports />
        </xsl:variable>
        <xsl:apply-templates select="exslt:node-set($html)/node()" mode="rep-refereed" />
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-imports />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="@*|node()" mode="rep-refereed">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()" mode="rep-refereed" />
    </xsl:copy>
  </xsl:template>

  <xsl:template match="div[@id='mir-metadata']/table[contains(concat(' ', @class, ' '), ' mir-metadata ')]"
    mode="rep-refereed">
    <xsl:copy>
      <xsl:apply-templates select="@*|node()" mode="rep-refereed" />
      <tr>
        <td valign="top" class="metaname">
          <xsl:value-of select="concat(i18n:translate('component.mods.metaData.dictionary.refereed'), ':')" />
        </td>
        <td class="metavalue">
          <xsl:value-of select="i18n:translate(concat('rep.refereed.value.', $refereed/@value))" />
          <xsl:if test="$refereed-show-popover">
            <div class="d-none" id="rep-refereed-popover-content">
              <table class="table table-sm table-borderless mb-0">
                <thead>
                  <tr>
                    <th>
                      <xsl:value-of select="i18n:translate('component.mods.metaData.dictionary.title')" />
                    </th>
                    <th>
                      <xsl:value-of select="i18n:translate('component.mods.metaData.dictionary.genre')" />
                    </th>
                    <th>
                      <xsl:value-of select="i18n:translate('component.mods.metaData.dictionary.refereed')" />
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="nodes" select="$refereed-level-4" />
                    <xsl:with-param name="level" select="4" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="nodes" select="$refereed-level-3" />
                    <xsl:with-param name="level" select="3" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="nodes" select="$refereed-level-2" />
                    <xsl:with-param name="level" select="2" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="nodes" select="$refereed-mods" />
                    <xsl:with-param name="level" select="1" />
                  </xsl:call-template>
                </tbody>
              </table>
            </div>
            <a id="rep-refereed-popover" class="personPopover ms-1"
              title="{i18n:translate('component.mods.metaData.dictionary.refereed')}">
              <span class="fa fa-info-circle" />
            </a>
          </xsl:if>
        </td>
      </tr>
    </xsl:copy>
  </xsl:template>

  <xsl:template name="refereed-level">
    <xsl:param name="nodes" />
    <xsl:param name="level" />
    <xsl:for-each select="$nodes">
      <xsl:variable name="title" select="mods:titleInfo/mods:title" />
      <xsl:variable name="genre" select="substring-after(mods:genre[contains(@authorityURI,
        concat('classifications/', $REP.Refereed.GenreClassId))]/@valueURI, '#')" />
      <xsl:variable name="value" select="mods:extension[@type='characteristics']/chars/@refereed" />
      <xsl:if test="$level = 1 or $title != '' or $genre != ''">
        <tr>
          <xsl:if test="$refereed/@level = $level and $value = $refereed/@value">
            <xsl:attribute name="class">fw-bold</xsl:attribute>
          </xsl:if>
          <td>
            <xsl:value-of select="$title" />
          </td>
          <td>
            <xsl:if test="$genre != ''">
              <xsl:value-of select="mcrxsl:getDisplayName($REP.Refereed.GenreClassId, $genre)" />
            </xsl:if>
          </td>
          <td>
            <xsl:if test="$value = 'yes' or $value = 'no' or $value = 'undetermined'">
              <xsl:value-of select="i18n:translate(concat('rep.refereed.value.', $value))" />
            </xsl:if>
          </td>
        </tr>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

</xsl:stylesheet>
