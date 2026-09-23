Image Hosting: imagekit.io
Text files: GitHub
Videos: Youtube, Rutube

# Translation Attribute

| Attribute Name | Possible value | Notes |

## Image `i`

Format: `i{Backend}{File}:{Width}{Loading}{Cache}`
Example: `i firstCentury:800pd`: Backend=default,File=firstCentury,Width=800,Loading=preload,Cache=default; `i firstCentury:800d`: Loading=default

- Backend: ` `=magekit.io (default)
- File: String
- Width: Integer, 0=layout fit  
- Loading: ``=lasy (load when visible), `p`=preload (load immidiatly)
- Cache: ``=simple (default), `d`=disk (store on disk)

## Video `v`

Format: `v:{Provider}{ID}`
Example: `v: xyz123` : Provider=Youtube,ID=xyz123

Provider: ` `=Youtube
ID: String

## Verse ``

Format: `{Number}`
Example: `1`: Number=1

- Number=1

## Text Style `s`

Format: `s{Font}{Style}`
Example: `s`: Style=body

- Font: ``=body (default), `T`=title, `H`=header, `S`=subheader, `C`=caption, `F`=footnote
- Style: `i`=italic, `_`=underline, `m`=monospaced, 

## Strong's Concordance `G` / `H`

Type=G,H
Number=integer; 