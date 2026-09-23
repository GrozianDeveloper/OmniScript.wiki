Translation original file
Must be efficient as possible (to reduce)
Image Hosting: imagekit.io
Text files: GitHub
Videos: Youtube, Rutube

# Translation Attribute

| Attribute Name | Possible value | Notes |

## Image `i`

Format: `i{Loading}{Cache}{Backend}{Width}{File}`
Example: `ipd800firstCentury`: Loading=preload,Cache=Disk,Backend=default,Width=800,File=firstCentury; `idfirstCentury`, Loading=Default, Width=layout fit

- Loading: ``=lasy (load when visible), `p`=preload (load immidiatly)
- Cache: ``=ram (default), `d`=disk (store on disk with StoredFileName={File})
- Backend (always Uppercased; cant end with Integer): ` `=magekit.io (default)
- Width: ``=layout fit, Integer=custom width, 0=width equal to Image.width
- File(cant start with Integer): String

## Video `v`

Format: `v{Provider}:{ID}`
Example: `v:xyz123`: Provider=Youtube,ID=xyz123

- Provider: ``=Youtube, `r`=RuTube
- ID: String

## Verse `{Number}`

Format: `{Number}`
Example: `1`: Number=1

- Number=1

## Text Style `s`

Format: `s{Font}{Style}`
Example: `s`: Style=body

- Font (always UPPERCASED): ``=body (default), `T`=title, `H`=header, `S`=subheader, `C`=caption, `F`=footnote
- Style (Optional): `i`=italic, `_`=underline, `m`=monospaced, 

## Strong's Concordance `G` / `H`

Format: `{Language}{Number}`
Example: `G1NHV`

- Language: `G` `H`
- Number (no `0` before number): Integer
...