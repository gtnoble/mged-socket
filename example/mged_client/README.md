# MGED Socket Client Example

This example demonstrates how to use the MGED_Socket library to create an interactive client that can connect to MGED socket servers and execute geometry editing commands.

## Overview

The MGED Socket Client is a command-line application that:

- Connects to MGED socket server via Unix domain sockets
- Provides an interactive shell for executing MGED commands
- Supports batch mode for scripting and automation
- Handles errors gracefully with comprehensive error reporting
- Uses simple whitespace tokenization for commands

## Building

Make sure you have [Alire](https://alire.ada.dev/) installed, then:

```bash
cd example/mged_client
alr build
```

## Usage

### Interactive Mode (Default)

```bash
./bin/mged_client <socket_path>
```

Example:
```bash
./bin/mged_client /tmp/mged.sock
```

### Batch Mode

```bash
./bin/mged_client -b <socket_path>
```

Examples:
```bash
# Execute single command
echo 'ls' | ./bin/mged_client -b /tmp/mged.sock

# Execute commands from file
./bin/mged_client -b /tmp/mged.sock < commands.txt
```

### Command-Line Options

- `-b` - Batch mode (read commands from stdin)
- `-h` - Show help message

## Interactive Mode Commands

Once connected in interactive mode, you can use these commands:

### MGED Commands
Type any MGED command and press Enter to execute it:

```
mged> ls
List of objects in the database...

mged> make sph.s sph 0 0 0 5
Sphere created at origin with radius 5

mged> draw sph.s
Drawing sphere...

mged> units mm
Units set to millimeters
```

### Special Commands
- `help` - Show help information
- `exit` or `quit` - Exit the client
- Ctrl+D - Exit the client (Unix)

## Example Session

```
$ ./bin/mged_client /tmp/mged.sock
MGED Socket Client (Interactive Mode)
======================================

Enter MGED commands one per line. Commands are sent automatically.
Special commands: 'exit', 'quit', or 'help'
Press Ctrl+D (Unix) or Ctrl+Z (Windows) to exit.

mged> ls
Objects in database:
  sph.s
  arb8.s

mged> make cone.s tgc 0 0 0 0 0 10 5 5 0 0
Cone created successfully

mged> draw cone.s
Drawing cone.s

mged> help

MGED Socket Client Help
======================

This client sends commands to an MGED socket server.
Type any MGED command and press Enter to execute it.

Examples:
  ls                       - List objects
  make sph.s sph 0 0 0 5   - Create a sphere
  draw sph.s               - Draw the sphere
  units mm                 - Set units to millimeters

Special commands:
  exit, quit  - Exit this client
  help        - Show this help

mged> quit

Goodbye!
```

## Batch Mode Example

Create a file `commands.txt`:
```
# Create some basic geometry
make sph.s sph 0 0 0 100
make cone.s tgc 0 0 0 0 0 200 50 50 0 0
make box.s arb8 -50 -50 -50 50 -50 -50 50 50 -50 -50 50 -50 -50 -50 50 50 -50 50 50 50 50 -50 50 50
ls
```

Run in batch mode:
```bash
./bin/mged_client -b /tmp/mged.sock < commands.txt
```

Output:
```
Sphere created

Cone created

Box created

Objects in database:
  sph.s
  cone.s
  box.s
```

## Features Demonstrated

### MGED_Socket Library Usage

This example showcases the following MGED_Socket library features:

1. **Connection Management**
   ```ada
   Connect (Conn, Socket_Path);
   Disconnect (Conn);
   ```

2. **Command Execution (Three Overloads)**
   ```ada
   -- No arguments
   Result := Execute_Command (Conn, "ls");
   
   -- Single argument
   Result := Execute_Command (Conn, "units", "mm");
   
   -- Multiple arguments
   Result := Execute_Command (Conn, "make", Args);
   ```

3. **Exception Handling**
   - `Connection_Error` - Socket connection failures
   - `Command_Error` - MGED command failures
   - `Timeout_Error` - Operation timeouts
   - `Protocol_Error` - Protocol violations
   - `Invalid_Input_Error` - Delimiter characters in input

4. **Automatic Resource Cleanup**
   - Connection automatically closed via controlled type finalization

### Command Tokenization

The client uses **simple whitespace tokenization**:
- Splits on spaces and tabs
- No quote handling for arguments with spaces
- Sufficient for 99% of MGED geometry commands

**Note:** This does not support quoted strings. Commands like:
```
title "My Model Description"
```
Should be avoided. Most MGED geometry commands use simple whitespace-separated numeric arguments and names without spaces.

## Architecture

The example is structured as a single Ada procedure with helper subprograms:

- **Main Program**: Command-line parsing, connection setup, mode dispatch
- **Run_Interactive**: Interactive REPL with prompt and special commands
- **Run_Batch**: Batch processing from stdin
- **Split_Command**: Simple whitespace tokenization
- **Execute_And_Display**: Command execution with exception handling
- **Print_Usage / Print_Help**: User documentation

## Error Handling

The client handles various error conditions gracefully:

- **Connection Errors**: Clear error messages when socket connection fails
- **Command Errors**: Display MGED command errors from server
- **Timeout Errors**: Report when operations exceed timeout (default 5000ms)
- **Protocol Errors**: Handle malformed responses
- **Invalid Input**: Detect protocol delimiter characters in user input
- **Cleanup**: Proper disconnection even when errors occur

## Common MGED Commands

Here are some commonly used MGED commands for testing:

### Database Information
```
ls                  - List all objects
summary             - Database summary
units               - Show current units
units mm            - Set units to millimeters
```

### Creating Primitives
```
make sph.s sph 0 0 0 100                        - Sphere at origin, radius 100
make cone.s tgc 0 0 0 0 0 200 50 50 0 0        - Cone (truncated general cone)
make box.s arb8 0 0 0 100 0 0 100 100 0 ...    - Arbitrary 8-vertex solid
```

### Display Operations
```
draw sph.s          - Draw an object
erase sph.s         - Erase from display
who                 - List displayed objects
```

### Object Operations
```
kill sph.s          - Delete an object
mv old.s new.s      - Rename an object
cp src.s dst.s      - Copy an object
```

## Extending the Example

You can extend this example by:

1. **Enhanced Tokenization**: Add quote-aware parsing for multi-word arguments
2. **Command History**: Implement readline-style history
3. **Tab Completion**: Add command/object name completion
4. **Colored Output**: Use ANSI escape codes for syntax highlighting
5. **Configuration**: Support for timeout and other connection options
6. **Script Recording**: Save command history to file

## Dependencies

This example depends on:

- **MGED_Socket**: The main MGED socket library (automatically resolved via Alire)
- **GNATCOLL**: For socket operations (transitive dependency)
- **Standard Ada Libraries**: Command_Line, Text_IO, Strings, Exceptions

## Compatibility

This example works with:

- MGED socket servers (started with `mged -s <socket_path>`)
- BRL-CAD 7.x and later with socket server support
- Unix-like systems (Linux, macOS, BSD) with Unix domain socket support

## Troubleshooting

### Common Issues

1. **"Failed to connect: Connection refused"**
   - Verify MGED server is running: `mged -s /tmp/mged.sock your.g`
   - Check that the socket path matches
   - Ensure socket file exists and has correct permissions

2. **"Connection timeout"**
   - Server may be unresponsive
   - Check MGED server process is still running
   - Default timeout is 5000ms

3. **"Command error: [error message]"**
   - The MGED command itself failed
   - Check command syntax and arguments
   - Use `help <command>` in MGED to see command documentation

4. **"Protocol error"**
   - Server sent malformed response
   - May indicate server crash or protocol mismatch
   - Check BRL-CAD version compatibility

### Debug Tips

- Start MGED server with: `mged -s /tmp/mged.sock test.g`
- Test connection with simple commands like `ls` or `units`
- Check MGED server console for error messages
- Verify socket file exists: `ls -la /tmp/mged.sock`
- Use batch mode for debugging specific command sequences

## License

This example is provided under the same license as the MGED_Socket library (MIT OR Apache-2.0 WITH LLVM-exception).

## See Also

- [MGED Socket Library Documentation](../../README.md)
- [BRL-CAD Documentation](https://brlcad.org/wiki/Documentation)
- [MGED Command Reference](https://brlcad.org/wiki/MGED)
