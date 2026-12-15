function Get-ResticStats {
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
      Name           : Get-ResticStats
      Version        : 1.2.0
      Created by     : Chucky2401
      Date created   : 07/07/2022
      Modified by    : Chucky2401
      Date modified  : 15/12/2026
      Change         : Use json format to get data
  #>
  [CmdletBinding()]
  Param (
    [Parameter(Mandatory = $false)]
    [String]$SnapshotId = $null
  )

  ## File
  $oStats = Start-Command -Title "Restic Stats" -FilePath restic -ArgumentList "stats $($SnapshotId) --json"
  $sRepoDataSize  = $oStats.stdout | ConvertFrom-Json

  ## Blob
  $oRawStats = Start-Command -Title "Restic Raw Stats" -FilePath restic -ArgumentList "stats $($SnapshotId) --mode raw-data --json"
  $sRepoBlobSize  = $oRawStats.stdout | ConvertFrom-Json

  # Scripts block
  $sbFileSizeInString = {
    return Format-ByteSize -Bytes $this.TotalFileSize
  }

  $sbBlobSizeInString = {
    return Format-ByteSize -Bytes $this.TotalBlobSize
  }

  # Pram Add-Member
  $hFileSizeInString = @{
    MemberType = "ScriptMethod"
    Name       = "FileSizeInString"
    Value      = $sbFileSizeInString
  }
  
  $hBlobSizeInString = @{
    MemberType = "ScriptMethod"
    Name       = "BlobSizeInString"
    Value      = $sbBlobSizeInString
  }

  # Parsing
  $iNbrSnapshots       = [int]$sRepoDataSize.snapshots_count
  $iNbrFilesBackup     = [int]$sRepoDataSize.total_file_count
  $fTotalFilesSize     = [int64]$sRepoDataSize.total_size
  $iNbrBlob            = [int]$sRepoBlobSize.total_blob_count
  $fTotalBlobSize      = [int64]$sRepoBlobSize.total_size

  # Ratio
  $fRatio = [Math]::Round($fTotalBlobSize/$fTotalFilesSize*100, 2)

  # Object creating
  $oStats = [PSCustomObject]@{
    PSTypeName             = 'Tjvs.Restic.Stats'
    SnapshotNumber         = $iNbrSnapshots
    TotalFileBackup        = $iNbrFilesBackup
    TotalFileSize          = $fTotalFilesSize
    TotalBlob              = $iNbrBlob
    TotalBlobSize          = $fTotalBlobSize
    Ratio                  = $fRatio
  }

  # Adding method
  $oStats | Add-Member @hFileSizeInString
  $oStats | Add-Member @hBlobSizeInString

  return $oStats
}
