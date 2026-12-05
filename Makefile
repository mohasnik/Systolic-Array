CXX := g++
CXXFLAGS := -std=c++17 -O2 -Wall -Wextra
CPPFLAGS := -I.
LDLIBS := -lsystemc -pthread

# Optional: make SYSTEMC_HOME=/path/to/systemc
ifdef SYSTEMC_HOME
SYSTEMC_LIBDIR ?= $(SYSTEMC_HOME)/lib
CPPFLAGS += -I$(SYSTEMC_HOME)/include
LDFLAGS += -L$(SYSTEMC_LIBDIR) -Wl,-rpath,$(SYSTEMC_LIBDIR)
else
CPPFLAGS += $(shell pkg-config --cflags systemc 2>/dev/null)
LDFLAGS += $(shell pkg-config --libs-only-L systemc 2>/dev/null)
endif

TARGET := build/systolic_array
SOURCES := main.cpp \
           ProcessingElement/PE_CT.cpp \
           systolicArray/systolicArr_CT.cpp
OBJECTS := $(SOURCES:%.cpp=build/%.o)
DEPS := $(OBJECTS:.o=.d)

.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CXX) $(LDFLAGS) -o $@ $^ $(LDLIBS)

build/%.o: %.cpp
	@mkdir -p $(@D)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -MMD -MP -c $< -o $@

run: $(TARGET)
	@mkdir -p output
	./$(TARGET)

clean:
	$(RM) $(OBJECTS) $(DEPS) $(TARGET)

-include $(DEPS)