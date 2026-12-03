<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:exslt="http://exslt.org/common"
  xmlns:i18n="xalan://org.mycore.services.i18n.MCRTranslation"
  xmlns:mcrxsl="xalan://org.mycore.common.xml.MCRXMLFunctions"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="exslt i18n mcrxsl mods">

  <xsl:import href="xslImport:modsmeta:metadata/rep-metadata-refereed.xsl" />
  <xsl:include href="resource:xsl/rep-refereed.xsl" />

  <xsl:param name="REP.Refereed.ShowToGuests" select="'true'" />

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

  <xsl:variable name="refereed-is-guest" select="mcrxsl:isCurrentUserGuestUser()" />

  <xsl:variable name="refereed-show" select="not($refereed-is-guest)
    or ($REP.Refereed.ShowToGuests = 'true' and ($refereed/@value = 'yes' or $refereed/@value = 'no'))" />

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
          <xsl:if test="not($refereed-is-guest)">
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
                    <xsl:with-param name="node" select="$refereed-level-4" />
                    <xsl:with-param name="level" select="4" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="node" select="$refereed-level-3" />
                    <xsl:with-param name="level" select="3" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="node" select="$refereed-level-2" />
                    <xsl:with-param name="level" select="2" />
                  </xsl:call-template>
                  <xsl:call-template name="refereed-level">
                    <xsl:with-param name="node" select="$refereed-mods" />
                    <xsl:with-param name="level" select="1" />
                    <xsl:with-param name="always" select="true()" />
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
    <xsl:param name="node" />
    <xsl:param name="level" />
    <xsl:param name="always" select="false()" />
    <xsl:variable name="title" select="$node/mods:titleInfo/mods:title" />
    <xsl:variable name="genre" select="substring-after(
      $node/mods:genre[contains(@authorityURI, 'classifications/mir_genres')]/@valueURI, '#')" />
    <xsl:if test="$always or $title != '' or $genre != ''">
      <tr>
        <xsl:if test="$refereed/@level = $level">
          <xsl:attribute name="class">fw-bold</xsl:attribute>
        </xsl:if>
        <td>
          <xsl:value-of select="$title" />
        </td>
        <td>
          <xsl:if test="$genre != ''">
            <xsl:value-of select="mcrxsl:getDisplayName('mir_genres', $genre)" />
          </xsl:if>
        </td>
        <td>
          <xsl:variable name="value" select="$node/mods:extension[@type='characteristics']/chars/@refereed" />
          <xsl:if test="$value = 'yes' or $value = 'no'">
            <xsl:value-of select="i18n:translate(concat('rep.refereed.value.', $value))" />
          </xsl:if>
        </td>
      </tr>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
