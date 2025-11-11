--  MGED Socket Protocol Implementation
--
--  This package implements the Unicode control character protocol used
--  by BRL-CAD's MGED socket server. Users typically don't need to use
--  this directly - use the high-level Client API instead.

with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

package MGED_Socket.Protocol is

   --  Protocol control characters (Unicode/ASCII)
   PROTOCOL_FS : constant Character := Character'Val (16#1C#);
   --  File Separator (message terminator)
   PROTOCOL_GS : constant Character := Character'Val (16#1D#);
   --  Group Separator (field separator)
   PROTOCOL_RS : constant Character := Character'Val (16#1E#);
   --  Record Separator (validation only, not used in protocol)

   --  Validate input string does not contain protocol delimiters
   --  Raises Invalid_Input_Error if delimiter found
   procedure Validate_Input (S : String; Field_Name : String);

   --  Encode command request into protocol format
   --  Format: <command>␝<arg1>␝<arg2>␝...␝<argN>␜
   --  Validates all inputs before encoding
   function Encode_Request
     (Command : String;
      Args    : MGED_Socket.String_Array) return String;

   --  Decode protocol response into components
   --  Format: <status>␝<result>␝<error>␜
   --  Raises Protocol_Error if response is malformed
   procedure Decode_Response
     (Buffer : String;
      Status : out Unbounded_String;
      Result : out Unbounded_String;
      Error  : out Unbounded_String);

   --  Parse message fields separated by GS, terminated by FS
   --  Returns array of field strings (unbounded for flexibility)
   type Unbounded_String_Array is array (Positive range <>) 
     of Unbounded_String;
   function Parse_Fields (Message : String) return Unbounded_String_Array;

end MGED_Socket.Protocol;
