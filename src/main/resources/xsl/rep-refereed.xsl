<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:mods="http://www.loc.gov/mods/v3"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="mods">

  <xsl:template name="get-refereed">
    <xsl:param name="mods" />
    <xsl:variable name="refereed" select="$mods/mods:extension[@type='characteristics']/chars/@refereed" />
    <xsl:choose>
      <xsl:when test="$refereed='yes'">
        <xsl:text>yes</xsl:text>
      </xsl:when>
      <xsl:when test="$refereed='no'">
        <xsl:text>no</xsl:text>
      </xsl:when>
      <xsl:otherwise>
        <xsl:text>undetermined</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

</xsl:stylesheet>
