Image Hosting: imagekit.io
Text files: GitHub
Videos: Youtube, Rutube

# Translation Attribute

| Attribute Name | Possible value | Notes |

## Image `i`

Format: `i{Backend}{File}:{Width}{Loading}{Cache}`
Example: `i firstCentury:800pd` (Backend=default,File=firstCentury,Width=800,Loading=)

Backend: ` `=magekit.io (default)
File: String
Width: Integer
Loading: ``=Lasy (load when visible), `p`=Preload (load immidiatly)
Cache: ``=Simple (default), `d`=Disk (store on disk)

## Video `v`

Format: `v:{Provider}{ID}`; eg: `v:yxyz123`

Provider: `y`=Youtube
ID: String

## Verse `v`

number=1

## Text Style `s`

## Strong's Concordance `G` / `H`

Type=G,H
Number=integer; 