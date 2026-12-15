function Format-ByteSize {
  <#
    .SYNOPSIS
      Returns statistics from Restic
    .DESCRIPTION
      Function to build complete statistics on Restic based on the results of the stats commands
    .OUTPUTS
      PSCustomObject with all stats
    .EXAMPLE
      Get-ResticStats
    .NOTES
      Name           : Format-ByteSize
      Version        : 1.0.0
      Created by     : Chucky2401
      Date created   : 15/12/2025
      Modified by    : Chucky2401
      Date modified  : 15/12/2025
      Change         : Created
  #>
  [CmdletBinding()]
  Param (
    [double]$Bytes
  )

  Process {
    $units = @(
      'bytes',
      'KiB',
      'MiB',
      'GiB',
      'TiB',
      'PiB'
    )
    $i = 0

    while ($Bytes -ge 1KB -and $i -lt ($units.Count - 1)) {
      $Bytes /= 1KB
      $i++
    }

    return "$([Math]::Round($Bytes, 3)) $($units[$i])"
  }
}
