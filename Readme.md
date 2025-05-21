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

FormLang++ streamlines the creation of HTML forms by letting users write concise, readable specifications. The project consists of a lexer (Flex) and parser (Bison) that translate `.txt` form definitions into HTML. It supports common field types, constraints, and comments, making it ideal for rapid prototyping and automation of form generation.

## Features

- **Simple DSL** for form definitions
- Supports text, email, password, number, checkbox, and submit fields
- Field constraints: `required`, `min`, `max`
- Multi-line and single-line comments
- Generates accessible and standards-compliant HTML
- Extensible for new field types and constraints

## Directory Structure

```
FormLang++/
├── formlang.l         # Flex lexer definition
├── formlang.y         # Bison parser definition
├── formlang.tab.c     # Generated parser C code
├── formlang.tab.h     # Generated parser header
├── lex.yy.c           # Generated lexer C code
├── formlang.exe       # Compiled executable (Windows)
├── input.txt          # Example input form definition
├── output.html        # Generated HTML output
├── FormLang++ Readme.md #
Readme.md          # Project documentation
```

## Getting Started

### Prerequisites

- **Flex** (lexical analyzer generator)
- **Bison** (parser generator)
- **GCC** or compatible C compiler
- Unix-like environment (Linux, macOS, or WSL recommended)

### Installation & Build

1. Clone the repository and enter the project directory.
2. Generate the lexer and parser:

```bash
flex formlang.l
bison -d formlang.y
gcc -o formlang++ formlang.tab.c lex.yy.c
```

Prepare your form definition in input.txt (see Example).

Run the compiler:

```bash
formlang++ < input.txt > output.html
```

The resulting HTML will be in `output.html`.

## Usage

1. **Write your form definition** in `input.txt` using the FormLang++ syntax.
2. **Compile** it as shown above.
3. **Use the generated HTML** in your web project.

## Language Reference

### Field Types

- `text "Label" identifier [constraints];`
- `email "Label" identifier [constraints];`
- `password "Label" identifier [constraints];`
- `number "Label" identifier [constraints];`
- `checkbox "Label" identifier [constraints];`
- `submit "Label" [identifier constraints];`

### Constraints

- `required` - Field must be filled
- `min=number` - Minimum value (for numbers, or minimum length for passwords)
- `max=number` - Maximum value (for numbers, or maximum length for passwords)

### Comments

- Block: `/* ... */`
- Line: `// ...`

### Form Structure

A form starts with:

form "Form Title" {
...fields...
}

## Example

**input.txt**

```formlang++
form "Advanced User Profile" {
    /* Personal Info Section */
    text "Full Legal Name" legal_name required;
    text "Preferred Nickname" nickname;
    email "Primary Email" primary_email required;
    email "Secondary Email" secondary_email;

    /* Security Section */
    password "Account Password" pwd required min=12;
    password "Password Hint" hint_password;

    /* Demographic Info */
    number "Age" user_age min=13 max=120 required;
    number "Height (cm)" height_cm min=50 max=250;
    number "Weight (kg)" weight_kg min=30;

    /* Preferences */
    checkbox "Enable Two-Factor Auth" enable_2fa required;
    checkbox "Subscribe to Newsletter" newsletter;
    checkbox "Accept Cookies" cookies;

    /* Complex Inputs */
    text "Special Characters: !@#$%^&*()" special_chars;
    number "Large Number Test" big_num max=9999999999;
    email "Long Email Test" very_long_email_field_name required;

    /* Multiple Submits */
    submit "Save Draft";
    submit "Final Submission" final_submit required;
}
```

**output.html**

```
<form>
<!-- Form: Advanced User Profile -->
<label for="legal_name">Full Legal Name</label>
<input type="text" id="legal_name" name="legal_name" required >
<label for="nickname">Preferred Nickname</label>
<input type="text" id="nickname" name="nickname" >
<label for="primary_email">Primary Email</label>
<input type="email" id="primary_email" name="primary_email" required >
<label for="secondary_email">Secondary Email</label>
<input type="email" id="secondary_email" name="secondary_email" >
<label for="pwd">Account Password</label>
<input type="password" id="pwd" name="pwd" required min="12" >
<label for="hint_password">Password Hint</label>
<input type="password" id="hint_password" name="hint_password" >
<label for="user_age">Age</label>
<input type="number" id="user_age" name="user_age" min="13" max="120" required >
<label for="height_cm">Height (cm)</label>
<input type="number" id="height_cm" name="height_cm" min="50" max="250" >
<label for="weight_kg">Weight (kg)</label>
<input type="number" id="weight_kg" name="weight_kg" min="30" >
<label><input type="checkbox" name="enable_2fa" required > Enable Two-Factor Auth</label>
<label><input type="checkbox" name="newsletter" > Subscribe to Newsletter</label>
<label><input type="checkbox" name="cookies" > Accept Cookies</label>
<label for="special_chars">Special Characters: !@#$%^&*()</label>
<input type="text" id="special_chars" name="special_chars" >
<label for="big_num">Large Number Test</label>
<input type="number" id="big_num" name="big_num" max="1410065407" >
<label for="very_long_email_field_name">Long Email Test</label>
<input type="email" id="very_long_email_field_name" name="very_long_email_field_name" required >
<button type="submit">Save Draft</button>
<button type="submit" name="final_submit" required >Final Submission</button>
</form>

```

## Extending FormLang++

To add new field types or constraints:

- Edit `formlang.l` to add new tokens.
- Update `formlang.y` to handle new grammar rules and code generation.
- Regenerate the parser and lexer, then rebuild.

## Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss your ideas. Make sure to update tests and documentation as appropriate.

## License

This project is licensed under the MIT License.

## Contact

For questions, suggestions, or contributions, please open an issue or contact it23400986@my.sliit.lk.
