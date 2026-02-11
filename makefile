copyGem: copyGem.o
	ld copyGem.o -o copyGem

copyGem.o: copyGem.asm
	nasm -f elf64 -o copyGem.o copyGem.asm

run: copyGem
	./copyGem
