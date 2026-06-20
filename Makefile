# Default target (optional, runs when you just type 'make')
all: compile

# 1. Compilation Step: Compiles all .v files into an executable named 'sim'
compile:
	iverilog -g2012 -o sim *.v

# 2. Simulation Step: Depends on 'compile', then runs the executable
sim: compile
	vvp sim

# 3. Waveform Viewer: Opens the generated .vcd file
wave:
	gtkwave *.vcd

# 4. Cleanup: Removes generated files
clean:
	rm -f sim *.vcd