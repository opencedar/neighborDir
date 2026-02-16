# neighborDir

An R package that generates typeset community directory PDFs from Google Sheets data. Configure your directory with a single YAML file, override any section with custom LaTeX, and render a print-ready PDF.

Originally built for the Battery Park Citizens' Association (Bethesda, MD), but designed to work for any neighborhood or community organization.

## Installation

```r
# Install from GitHub
devtools::install_github("opencedar/neighborDir")
```

### System requirements

- **R** (>= 4.1.0)
- **pandoc** — install via `install.packages("pandoc"); pandoc::pandoc_install()`
- **A LaTeX distribution** — [TinyTeX](https://yihui.org/tinytex/) is recommended: `tinytex::install_tinytex()`

## Quick start

```r
library(neighborDir)

# 1. Scaffold a new project
new_directory_project("my_directory", org_name = "My Neighborhood")

# 2. Edit my_directory/_directory.yml with your:
#    - Google Sheet URL
#    - Year range
#    - Board members
#    - Contact info

# 3. Copy your images into my_directory/images/

# 4. Render the PDF
render_directory("my_directory")
```

## How it works

1. **`new_directory_project()`** creates a project folder with a `_directory.yml` config template and an `images/` directory
2. You populate the YAML with your organization's details and point it at a publicly shared Google Sheet containing resident data
3. **`render_directory()`** fetches the spreadsheet, processes the data, and renders a PDF via R Markdown and LaTeX

## Configuration

All yearly configuration lives in `_directory.yml`:

```yaml
google_sheet_url: "https://docs.google.com/spreadsheets/d/..."
year_range: "2025-2026"
org_name: "Your Neighborhood"
directory_title: "The Title of Your Directory"
contact_email: "directory@example.com"

title_page:
  subtitle: ~
  cover_image: "images/cover.jpg"

board:
  officers:
    - title: "President"
      name: "Jane Smith"
  directors:
    - "John Doe"
  members_at_large:
    - "Alice Johnson"
  committee_chairs:
    - committee: "House"
      chair: "Bob Wilson"
  caretaker_info: "Contact info here."

sections:
  community_map: ~      # use package default
  about: ~
  history: ~
  tennis: false          # omit this section
  bylaws: "my_bylaws.tex"  # use your own file
```

### Section overrides

Each static section (history, bylaws, house rules, etc.) supports three modes:

| Config value | Behavior |
|---|---|
| `~` (null) | Use the package's built-in default |
| `false` | Omit the section entirely |
| `"path/to/file.tex"` | Use your own custom `.tex` file |

To get editable copies of all defaults, use `include_sample_sections = TRUE`:

```r
new_directory_project("my_dir", include_sample_sections = TRUE)
```

## Google Sheet format

The Google Sheet must be publicly shared (anyone with the link can view). Required columns:

| Column | Description |
|---|---|
| `LastName1`, `FirstName1` | Primary resident |
| `LastName2`, `FirstName2` | Second resident (optional) |
| `LastName3/4`, `FirstName3/4` | Additional residents (optional) |
| `StreetNumber`, `StreetName` | Address |
| `HomePhone` | Household phone (optional) |
| `CellPhone1/2`, `Email1/2` | Per-person contact info (optional) |
| `HomeEmail` | Shared household email (optional) |
| `ChildName1-6`, `ChildYearBorn1-6` | Children (optional) |
| `BusinessName` | Home business (optional) |
| `VacantForSale` | Flag to exclude from directory |
| `Absentee` | Flag for absentee owners |

## License

MIT
