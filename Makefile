ifeq ($(OS),Windows_NT)
	SHELL := cmd.exe
	EXEEXT = .exe
else
	EXEEXT =
endif

CC = gcc
CPPFLAGS = $(addprefix -I,$(sort $(SRC) $(dir $(LIB_SRCS))))
OPT ?= 0
CFLAGS = -Wall -Wextra -O$(OPT)
LDFLAGS =
LDLIBS =

MAIN = main
SRC = src
OBJ = obj
BIN = bin

EXE = $(BIN)/$(MAIN)$(EXEEXT)

BIN_SRCS = $(wildcard $(SRC)/*.c)
LIB_SRCS = $(wildcard $(SRC)/*/*.c)
ALL_SRCS = $(BIN_SRCS) $(LIB_SRCS)

LIB_OBJS = $(patsubst $(SRC)/%.c,$(OBJ)/%.o,$(LIB_SRCS))
ALL_OBJS = $(patsubst $(SRC)/%.c,$(OBJ)/%.o,$(ALL_SRCS))
BINS = $(patsubst $(SRC)/%.c,$(BIN)/%$(EXEEXT),$(BIN_SRCS))
DEPS = $(patsubst $(SRC)/%.c,$(OBJ)/%.d,$(ALL_SRCS))

all: $(BINS)

$(BIN)/%$(EXEEXT): $(OBJ)/%.o $(LIB_OBJS)
ifeq ($(OS),Windows_NT)
	@if not exist "$(subst /,\,$(@D))" mkdir "$(subst /,\,$(@D))"
else
	@mkdir -p $(@D)
endif
	$(CC) $(LDFLAGS) $^ $(LDLIBS) -o $@

$(OBJ)/%.o: $(SRC)/%.c
ifeq ($(OS),Windows_NT)
	@if not exist "$(subst /,\,$(@D))" mkdir "$(subst /,\,$(@D))"
else
	@mkdir -p $(@D)
endif
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

run: $(EXE)
ifeq ($(OS),Windows_NT)
	@"$(subst /,\,$(EXE))"
else
	@./$(EXE)
endif

hot:
	@nodemon -w $(SRC) -e c,h -x "$(MAKE) run || exit 1"

clean:
ifeq ($(OS),Windows_NT)
	@if exist "$(BIN)" rmdir /s /q "$(BIN)"
	@if exist "$(OBJ)" rmdir /s /q "$(OBJ)"
else
	@rm -rf $(BIN) $(OBJ)
endif

.SECONDARY: $(ALL_OBJS)
-include $(DEPS)

.PHONY: all run hot clean
