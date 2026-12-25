ifeq ($(OS),Windows_NT)
	SHELL := cmd.exe
	EXEEXT = .exe
else
	EXEEXT =
endif

CC = gcc
CPPFLAGS = $(addprefix -I,$(sort $(SRC) $(dir $(LIB_SRCS))))
OPT ?= 3
CFLAGS = -Wall -Wextra -O$(OPT)
LDFLAGS =
LDLIBS = -lm

NAME = main
SRC = src
OBJ = obj
BIN = bin
TEST = test

EXE = $(BIN)/$(NAME)$(EXEEXT)

BIN_SRCS = $(wildcard $(SRC)/*.c)
LIB_SRCS = $(wildcard $(SRC)/*/*.c)
ALL_SRCS = $(BIN_SRCS) $(LIB_SRCS)

LIB_OBJS = $(patsubst $(SRC)/%.c,$(OBJ)/%.o,$(LIB_SRCS))
BIN_OBJS = $(patsubst $(SRC)/%.c,$(OBJ)/%.o,$(BIN_SRCS))
BINS = $(patsubst $(SRC)/%.c,$(BIN)/%$(EXEEXT),$(BIN_SRCS))
DEPS = $(patsubst $(SRC)/%.c,$(OBJ)/%.d,$(ALL_SRCS))

TEST_SRCS = $(wildcard $(TEST)/*.c)
TEST_BINS = $(patsubst $(TEST)/%.c,$(BIN)/$(TEST)/%$(EXEEXT),$(TEST_SRCS))
TEST_DEPS = $(patsubst $(TEST)/%.c,$(BIN)/$(TEST)/%.d,$(TEST_SRCS))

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

test: $(TEST_BINS)
ifeq ($(OS),Windows_NT)
	@for %%t in ($(subst /,\,$(TEST_BINS))) do (echo Running %%t & "%%t" & if errorlevel 1 exit /b 1)
else
	@bash $(TEST)/run_tests.sh $(TEST_BINS)
endif

$(BIN)/$(TEST)/%$(EXEEXT): $(TEST)/%.c $(LIB_OBJS)
ifeq ($(OS),Windows_NT)
	@if not exist "$(subst /,\,$(@D))" mkdir "$(subst /,\,$(@D))"
else
	@mkdir -p $(@D)
endif
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) $< $(LIB_OBJS) -MMD -MP -MF $(BIN)/$(TEST)/$*.d -MT $@ $(LDLIBS) -o $@

hot: hot-run

hot-run:
ifeq ($(OS),Windows_NT)
	@nodemon -w $(SRC) -e c,h -x "$(MAKE) run || exit 1"
else
	@find $(SRC) -type f | entr -c $(MAKE) run
endif

hot-test:
ifeq ($(OS),Windows_NT)
	@nodemon -w $(SRC) -w $(TEST) -e c,h,sh -x "$(MAKE) test || exit 1"
else
	@find $(SRC) $(TEST) -type f | entr -c $(MAKE) test
endif

clean:
ifeq ($(OS),Windows_NT)
	@if exist "$(BIN)" rmdir /s /q "$(BIN)"
	@if exist "$(OBJ)" rmdir /s /q "$(OBJ)"
else
	@rm -rf $(BIN) $(OBJ)
endif

.SECONDARY: $(LIB_OBJS) $(BIN_OBJS)
-include $(DEPS) $(TEST_DEPS)

.PHONY: all run test hot hot-run hot-test clean
