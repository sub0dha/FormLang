# FormLang++

FormLang++ is a domain-specific language (DSL) and toolchain for defining complex HTML forms using a simple, readable syntax. It allows users to describe form structure, fields, and constraints in a custom language, which is then compiled to standard HTML.

## Table of Contents

- [About](#about)
- [Features](#features)
- [Directory Structure](#directory-structure)
- [Getting Started](#getting-started)
- [Usage](#usage)
- [Language Reference](#language-reference)
- [Example](#example)
- [Extending FormLang++](#extending-formlang)
- [Contributing](#contributing)
- [License](#license)
- [Contact](#contact)

## About

FormLang++ streamlines the creation of HTML forms by letting users write concise, readable specifications. The project consists of a lexer (Flex) and parser (Bison) that translate `.fml` form definitions into HTML. It supports common field types, constraints, and comments, making it ideal for rapid prototyping and automation of form generation.

## Features

- **Simple DSL** for form definitions
- Supports a variety of field types:
  - text
  - textarea
  - email
  - password
  - number
  - date
  - checkbox
  - radio (with option blocks)
  - dropdown
  - file
  - submit
- Field constraints with flexible whitespace: `required`, `min = value`, `max = value`, etc.
- Multi-line and single-line comments
- Generates accessible and standards-compliant HTML
- Extensible for new field types and constraints

## Directory Structure

```
FormLang++/
├── src/              # Main source code
│   ├── formlang.l    # Flex lexer definition
│   └── formlang.y    # Bison parser definition
├── build/            # Generated code
│   ├── lex.yy.c      # Generated lexer code
│   ├── formlang.tab.c # Generated parser code
│   └── formlang.tab.h # Generated parser header
├── input/            # Input form definitions
│   ├── example.fml   # Example input form
│   ├── radio.fml     # Radio button example
│   ├── profile.fml   # Complex profile form example
│   └── whitespace.fml # Whitespace flexibility example
├── output/           # Generated HTML outputs
├── backup/           # Backup versions
├── new/              # Alternative implementations
├── Makefile          # Build and test automation
├── formlang.exe      # Compiled executable
└── ebnf.txt          # Language specification in EBNF
```

## Getting Started

### Prerequisites

- **Flex** (lexical analyzer generator)
- **Bison** (parser generator)
- **GCC** or compatible C compiler
- Windows CMD or Unix-like environment (Linux, macOS)

### Installation

1. Clone the repository:

   ```
   git clone https://github.com/it23400986/formlang.git
   cd FormLang++
   ```

2. Build the project:
   ```
   make all
   ```

## Usage

1. Write your form definition in a `.fml` file:

   ```
   form "Contact Form" {
       text "Name" username required;
       email "Email Address" email required;
       textarea "Message" message rows=5 cols=40;
       checkbox "Subscribe to newsletter" subscribe;
       submit "Send Message";
   }
   ```

2. Compile your form to HTML:

   ```
   ./formlang < input/yourform.fml > output/yourform.html
   ```

3. Use the generated HTML in your web project.

### Makefile Commands

- `make all` - Build the main compiler
- `make new` - Build alternative implementation
- `make clean` - Clean build files
- `make run` - Run compiler with radio form example
- `make run-profile` - Run compiler with profile form example
- `make run-whitespace` - Run compiler with whitespace form example
- `make test-all` - Run compiler with all examples
- `make structure` - Display project structure information

## Language Reference

### Basic Structure

```
form "Title" {
    // form fields go here
}
```

### Field Types

- `text "Label" identifier [constraints];`
- `textarea "Label" identifier [constraints];`
- `email "Label" identifier [constraints];`
- `password "Label" identifier [constraints];`
- `number "Label" identifier [constraints];`
- `date "Label" identifier [constraints];`
- `checkbox "Label" identifier [constraints];`
- `radio "Label" identifier [constraints] { options };`
- `dropdown "Label" identifier [constraints];`
- `file "Label" identifier [constraints];`
- `submit "Button Text";`

### Radio Button Options

```
radio "Preferred Contact" contact {
    option "Email" email checked;
    option "Phone" phone;
    option "Mail" mail;
}
```

### Constraints

- `required` - Field is required
- `min = value` - Minimum value (for number) or length (for text)
- `max = value` - Maximum value (for number) or length (for text)
- `pattern = "regex"` - Regular expression pattern
- `rows = value` - Number of rows (for textarea)
- `cols = value` - Number of columns (for textarea)
- `checked` - Default checked state (for checkbox/radio)
- `options = "Option1, Option2, Option3"` - Options for dropdown
- `accept = ".pdf,.doc,.docx"` - Accepted file types

### Comments

```
// Single-line comment

/*
  Multi-line
  comment
*/
```

## Example

```
form "Contact Form" {
    text "Full Name" name required;
    email "Email Address" email required;
    radio "Contact Method" contact_method required {
        option "Email" email checked;
        option "Phone" phone;
        option "Mail" mail;
    }
    textarea "Message" message rows=5 cols=40 required;
    checkbox "Subscribe to newsletter" subscribe;
    submit "Send Message";
}
```

## Extending FormLang++

To add new field types or constraints:

1. Update the lexer (`src/formlang.l`) to recognize new tokens
2. Update the parser (`src/formlang.y`) to handle new grammar rules
3. Add appropriate HTML generation for new fields/constraints
4. Update the language documentation and EBNF specification

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

Your Name - your.email@example.com

Project Link: [https://github.com/yourusername/formlang-plus-plus](https://github.com/yourusername/formlang-plus-plus)
