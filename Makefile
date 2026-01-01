CROSS_COMPILE = riscv64-elf-
CFLAGS = -nostdlib -fno-builtin -march=rv64ima -mabi=lp64 -ggdb -Wall -Wextra -Ttext=0x80000000

QEMU = qemu-system-riscv64
QFLAGS = -nographic -smp 1 -machine virt -bios none

GDB = gdb
GDBINIT = gdbinit

SRC = main.s
EXE = main

.DEFAULT_GOAL := all
all:
	@$(CROSS_COMPILE)gcc $(CFLAGS) -o $(EXE).elf $(SRC)
	@$(CROSS_COMPILE)objcopy -O binary $(EXE).elf $(EXE).bin

.PHONY: run
run: all
	@echo "Press Ctrl-A then X to exit QEMU"
	@echo "--------------------------------"
	@echo "No output, please run 'make debug' to see details"
	@$(QEMU) $(QFLAGS) -kernel $(EXE).elf

.PHONY: debug
debug: all
	@echo "Press Ctrl-C and then input 'quit' to exit GDB and QEMU"
	@echo "-------------------------------------------------------"
	@$(QEMU) $(QFLAGS) -kernel $(EXE).elf -s -S &
	@$(GDB) $(EXE).elf -q -x $(GDBINIT)

.PHONY: clean
clean:
	@rm -f $(EXE).elf $(EXE).bin

.PHONY: check
check:
	@./check_env.sh -t $(CROSS_COMPILE)gcc \
				    -t $(CROSS_COMPILE)objcopy \
				    -t $(QEMU) \
				    -t $(GDB) \
				    -f $(SRC) \
				    -f $(GDBINIT)

.PHONY: help
help:
	@echo "Available Targets:"
	@echo "  make all     # build all files (default)"
	@echo "  make run     # run program in qemu"
	@echo "  make debug   # start gdb remote debug server"
	@echo "  make clean   # clean build files"
	@echo "  make check   # check environment"
	@echo "  make help    # display this message"
