CC     = gcc
CFLAGS = -Wall -O2
TARGET = 2023510135

all: $(TARGET)

$(TARGET): src/2023510135.c
	$(CC) $(CFLAGS) -o $@ $<

run: $(TARGET)
	./$(TARGET)

clean:
	rm -f $(TARGET) records.dat

.PHONY: all run clean
