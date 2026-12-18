<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:param name="REP.Refereed.Inherit" select="'false'" />

  <xsl:template name="get-refereed">
    <xsl:param name="mods" />
    <xsl:param name="inherit" select="$REP.Refereed.Inherit = 'true'" />
    <xsl:param name="level" select="1" />
    <xsl:variable name="refereed" select="$mods/mods:extension[@type='characteristics']/chars/@refereed" />
    <xsl:variable name="hosts" select="$mods/mods:relatedItem[@type='host' or @type='series']" />
    <xsl:choose>
      <xsl:when test="$refereed='yes'">
        <refereed value="yes" level="{$level}" />
      </xsl:when>
      <xsl:when test="$refereed='no'">
        <refereed value="no" level="{$level}" />
      </xsl:when>
      <xsl:when test="$refereed='undetermined'">
        <refereed value="undetermined" level="{$level}" />
      </xsl:when>
      <xsl:when test="$inherit and $level &lt; 4 and exists($hosts)">
        <xsl:call-template name="get-refereed">
          <xsl:with-param name="mods" select="$hosts" />
          <xsl:with-param name="inherit" select="$inherit" />
          <xsl:with-param name="level" select="$level + 1" />
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <refereed value="undetermined" level="0" />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
