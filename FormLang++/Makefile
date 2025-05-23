all:
	flex -o build/lex.yy.c src/formlang.l
	bison -d -o build/formlang.tab.c src/formlang.y
	gcc build/lex.yy.c build/formlang.tab.c -o formlang
new:
	flex -o build/lex.yy.c new/formlang.l.new
	bison -d -o build/formlang.tab.c new/formlang.y.new
	gcc build/lex.yy.c build/formlang.tab.c -o formlang++
clean:
	-del /F build\*.* formlang.exe formlang++ 2>nul
run:
	.\formlang.exe < input\radio.fml > output\outta.html

run-profile:
	.\formlang.exe < input\profile.fml > output\profile.html

run-whitespace:
	.\formlang.exe < input\whitespace.fml > output\whitespace.html

test-all: all
	.\formlang.exe < input\radio.fml > output\radio.html
	.\formlang.exe < input\profile.fml > output\profile.html
	.\formlang.exe < input\whitespace.fml > output\whitespace.html

structure:
	@echo "Project Structure:"
	@echo "- src/       : Main source files (formlang.l, formlang.y)"
	@echo "- new/       : Alternative implementations (.l.new, .y.new)"
	@echo "- backup/    : Backup files (.l.bak, .y.bak)"
	@echo "- build/     : Generated files (lex.yy.c, formlang.tab.c, etc.)"
	@echo "- input/     : Input test files (.fml)"
	@echo "- output/    : Generated HTML output files"
