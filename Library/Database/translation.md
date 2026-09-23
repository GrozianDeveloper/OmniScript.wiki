Image Hosting: imagekit.io
Text files: GitHub
Videos: Youtube, Rutube

# Translation Attribute

| Attribute Name | Possible value | Notes |

## Image `i`

Format: `i{Loading}{Cache}{Backend}{Width}{File}`
Example: `ipd800firstCentury`: Loading=preload,Cache=default,Backend=default,Width=800,File=firstCentury; `idfirstCentury`, Loading=Default

- Loading: ``=lasy (load when visible), `p`=preload (load immidiatly)
- Cache: ``=ram (default), `d`=disk (store on disk with StoredFileName={File})
- Backend (always Uppercased; cant end with Integer): ` `=magekit.io (default)
- Width: Integer=custom width, ``=layout fit, 0=width equal to Image.width
- File(cant start with Integer): String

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

- Font (always Uppercased): ``=body (default), `T`=title, `H`=header, `S`=subheader, `C`=caption, `F`=footnote
- Style (Optional): `i`=italic, `_`=underline, `m`=monospaced, 

## Strong's Concordance `G` / `H`

Type=G,H
Number=integer; 