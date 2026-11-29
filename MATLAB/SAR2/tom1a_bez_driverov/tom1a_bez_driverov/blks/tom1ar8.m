function tom1ar8(block)
% define instance variables
% @version_date   170320_2100
% @version_matlab 2007b
%% ---------------------------------------------------------

comPort = '';
baudRate = '';

%%
%% The setup method is used to setup the basic attributes of the
%% S-function such as ports, parameters, etc. Do not add any other
%% calls to the main body of the function.  
%%   
setup(block);
  
%endfunction

%% Function: setup ===================================================
%% Abstract:
%%   Set up the S-function block's basic characteristics such as:
%%   - Input ports
%%   - Output ports
%%   - Dialog parameters
%%   - Options
%% 
%%   Required         : Yes
%%   C-Mex counterpart: mdlInitializeSizes
%%
function setup(block)

% Register number of ports
block.NumInputPorts  = 3;
block.NumOutputPorts = 17;

% Setup port properties to be inherited or dynamic
block.SetPreCompInpPortInfoToDynamic;
block.SetPreCompOutPortInfoToDynamic;

% Register the parameters.
block.NumDialogPrms     = 6; % scale factor
block.DialogPrmsTunable = {'Nontunable', 'Nontunable', 'Nontunable', 'Nontunable', 'Nontunable', 'Nontunable'};

% Register sample times
%  [0 offset]            : Continuous sample time
%  [positive_num offset] : Discrete sample time
%
%  [-1, 0]               : Inherited sample time
%  [-2, 0]               : Variable sample time
block.SampleTimes = [block.DialogPrm(1).Data 0];

%% -----------------------------------------------------------------
%% The M-file S-function uses an internal registry for all
%% block methods. You should register all relevant methods
%% (optional and required) as illustrated below. You may choose
%% any suitable name for the methods and implement these methods
%% as local functions within the same file. See comments
%% provided for each function for more information.
%% -----------------------------------------------------------------

block.RegBlockMethod('CheckParameters', @CheckPrms); % methods called during update diagram/compilation.
block.RegBlockMethod('SetInputPortSamplingMode',@SetInputPortSamplingMode);
block.RegBlockMethod('PostPropagationSetup',    @DoPostPropSetup);
block.RegBlockMethod('InitializeConditions', @InitializeConditions);
block.RegBlockMethod('Start', @Start);
block.RegBlockMethod('Outputs', @Outputs);     % Required
block.RegBlockMethod('Update', @Update);
block.RegBlockMethod('Derivatives', @Derivatives);
block.RegBlockMethod('Terminate', @Terminate); % Required

function CheckPrms(block)
    try
        validateattributes(block.DialogPrm(1).Data, {'numeric'}, {'real', 'scalar', 'nonzero'}); % sample time
        validateattributes(block.DialogPrm(2).Data, {'char'}, {'nonempty'}); % serial port
        validateattributes(block.DialogPrm(3).Data, {'numeric'}, {'integer', 'scalar', 'nonzero'}); % baudrate
        validateattributes(block.DialogPrm(4).Data, {'numeric'}, {'real', 'scalar'}); % temp filter constatnt
        validateattributes(block.DialogPrm(5).Data, {'numeric'}, {'real', 'scalar'}); % light filter constatnt
        validateattributes(block.DialogPrm(6).Data, {'numeric'}, {'real', 'scalar'}); % fan filter constatnt
    catch %#ok<CTCH>
        throw(MSLException(block.BlockHandle, ...
            'Simulink:Parameters:BlkParamUndefined', ...
            'Invalid parameters for TOM block'));
    end        
%end


%%
%% PostPropagationSetup:
%%   Functionality    : Setup work areas and state variables. Can
%%                      also register run-time methods here
%%   Required         : No
%%   C-Mex counterpart: mdlSetWorkWidths
%%
function DoPostPropSetup(block)
    if block.SampleTimes(1) == 0
        throw(MSLException(block.BlockHandle, ...
              'The TOM library blocks can only handle discrete sample times'));
    end
    
%%
%% InitializeConditions:
%%   Functionality    : Called at the start of simulation and if it is 
%%                      present in an enabled subsystem configured to reset 
%%                      states, it will be called when the enabled subsystem
%%                      restarts execution to reset the states.
%%   Required         : No
%%   C-MEX counterpart: mdlInitializeConditions
%%
function InitializeConditions(block)
    block.OutputPort(1).Data = 0;
    block.OutputPort(2).Data = 0;
    block.OutputPort(3).Data = 0;
    block.OutputPort(4).Data = 0;
    block.OutputPort(5).Data = 0;
    block.OutputPort(6).Data = 0;
    block.OutputPort(7).Data = 0;
    block.OutputPort(8).Data = 0;
    block.OutputPort(9).Data = 0;
    block.OutputPort(10).Data = 0;
    block.OutputPort(11).Data = 0;
    block.OutputPort(12).Data = 0;
    block.OutputPort(13).Data = 0;
    block.OutputPort(14).Data = 0;
    block.OutputPort(15).Data = 0;
    block.OutputPort(16).Data = 0;
    block.OutputPort(17).Data = 0;
%end InitializeConditions


%%
%% Start:
%%   Functionality    : Called once at start of model execution. If you
%%                      have states that should be initialized once, this 
%%                      is the place to do it.
%%   Required         : No
%%   C-MEX counterpart: mdlStart
%%
function Start(block)
    global s;
    global swver;

    comPort = block.DialogPrm(2).Data;
    baudRate = block.DialogPrm(3).Data;

    % check param for com port
    if ~ischar(comPort),
        error('Error: The input argument for COM port must be a string, e.g. ''COM33'' or ''/dev/ttyUSB0'' ');
    end
    
    % check port
    if exist('instrhwinfo') == 2
      serialInfo = instrhwinfo('serial');
      if find(strcmp(comPort, serialInfo.AvailableSerialPorts)) == 0
        error(['Error: port ''' comPort ''' is not available!']);
        %error(['Try one of these: ' strjoin(serialInfo.AvailableSerialPorts, ', ')]);
      end
    end

    % check if we are already connected
    if isa(s, 'serial') && isvalid(s) && strcmpi(get(s,'Status'),'open'),
        disp(['It looks like TOM is already connected to port ' comPort ]);
        disp('Delete the object to force disconnection');
        disp('before attempting a connection to a different port.');
    end

    % check whether serial port is currently used by MATLAB
    if ~isempty(instrfind({'Port'},{comPort})),
        disp(['The port ' comPort ' is already used by MATLAB']);
        disp(['If you are sure that TOM is connected to ' comPort]);
        disp('then delete the object, execute:');
        disp(['  delete(instrfind({''Port''},{''' comPort '''}))']);
        disp('to delete the port, disconnect the cable, reconnect it,');
        error(['Error: Port ' comPort ' already used by MATLAB']);
    end
    
%    s=serial(comPort, 'BaudRate', baudRate, 'Timeout', 1);
    s = serial(comPort); %assigns the object s to serial port
    set(s, 'InputBufferSize', 512); %number of bytes in inout buffer
%    set(s, 'FlowControl', 'hardware');
    set(s, 'BaudRate', baudRate);
    set(s, 'Parity', 'none');
    set(s, 'DataBits', 8);
    set(s, 'StopBit', 1);
    set(s, 'Timeout',0.5);
%    set(s, 'Terminator', '');

    % open port
    try
        fopen(s);
    catch
        error(['Error: Could not open port: ' comPort]);
        error(['Check, if the settings of the COM port and baud rate are correct.']);
        delete(s);
    end

   % it takes several seconds before any operation could be attempted
    fprintf(2,'Attempting connection .');
    for i=1:3,
        pause(1);
        fprintf(2,'.');
    end
    fprintf(2,'\n');

    % SEND NULL -----------------------------------------------------------
    try
        fprintf(s, '%s', '\n', 'sync');
    catch err
    end
    % SEND NULL -----------------------------------------------------------

    % GET SERIAL NUM ------------------------------------------------------
    snnum = '';
    try
        fprintf(s, '%s', '$GSN*5A\n', 'sync');
        snnum = fscanf(s,'%s');
        fprintf(2,'TOM-SN: %s\n', snnum);
    catch err
        error(['Error: Unable to read data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % GET SERIAL NUM ------------------------------------------------------

    % GET HWVER CMD -------------------------------------------------------
    shwver = '';
    try
        fprintf(s, '%s', '$GHV*59\n', 'sync');
        shwver = str2num(fscanf(s,'%s'));
        fprintf(2,'TOM-HW: %s\n', shwver);
    catch err
        error(['Error: Unable to read data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % GET HWVER CMD -------------------------------------------------------

    % GET SWVER CMD -------------------------------------------------------
    sswver = '';
    try
        fprintf(s, '%s', '$GSV*42\n', 'sync');
        sswver = fscanf(s,'%s');
        swver = str2num(sswver);
        fprintf(2,'TOM-SW: %s\n', sswver);
    catch err
        error(['Error: Unable to read data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % GET SWVER CMD -------------------------------------------------------

    % SEND CMD ------------------------------------------------------------
    % Posleme parametre filtrov (teplota, svetlo, ventilator)
    fprintf(2,'Sending filters parametrers ...\n');
    msg = sprintf('SFP,%3.3f,%3.3f,%3.3f', block.DialogPrm(4).Data, block.DialogPrm(5).Data, block.DialogPrm(6).Data);

    crc = 0;
    for n=1:length(msg)
      crc = bitxor(crc,uint8(msg(n)));
    end
    crchex = dec2hex(crc);

    cmd = sprintf('$%s*%s\n', msg, crchex);
    try
        fprintf(s, '%s', cmd, 'sync');
    catch err,
        error(['Error: Unable to send data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % SEND CMD ------------------------------------------------------------
    
    % SEND CMD ------------------------------------------------------------
    % Posleme prikaz na spustenie experimentu
    fprintf(2,'Starting Up experiment ...\n');
    msg = 'SSE';

    crc = 0;
    for n=1:length(msg)
      crc = bitxor(crc,uint8(msg(n)));
    end
    crchex = dec2hex(crc);

    cmd = sprintf('$%s*%s\n', msg, crchex);
    try
        fprintf(s, '%s', cmd, 'sync');
    catch err,
        error(['Error: Unable to send data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % SEND CMD ------------------------------------------------------------
%end function

function SetInputPortSamplingMode(block, idx, fd)
  block.InputPort(idx).SamplingMode = fd;

  block.OutputPort(1).SamplingMode = fd;
  block.OutputPort(2).SamplingMode = fd;
  block.OutputPort(3).SamplingMode = fd;
  block.OutputPort(4).SamplingMode = fd;
  block.OutputPort(5).SamplingMode = fd;
  block.OutputPort(6).SamplingMode = fd;
  block.OutputPort(7).SamplingMode = fd;
  block.OutputPort(8).SamplingMode = fd;
  block.OutputPort(9).SamplingMode = fd;
  block.OutputPort(10).SamplingMode = fd;
  block.OutputPort(11).SamplingMode = fd;
  block.OutputPort(12).SamplingMode = fd;
  block.OutputPort(13).SamplingMode = fd;
  block.OutputPort(14).SamplingMode = fd;
  block.OutputPort(15).SamplingMode = fd;
  block.OutputPort(16).SamplingMode = fd;
  block.OutputPort(17).SamplingMode = fd;

%%
%% Outputs:
%%   Functionality    : Called to generate block outputs in
%%                      simulation step
%%   Required         : Yes
%%   C-MEX counterpart: mdlOutputs
%%
function Outputs(block)
    global s;
    global swver;

    % SEND CMD ------------------------------------------------------------
    % Posleme hodnoty vykonu (ziarovka, ventilator, led)
    msg = sprintf('SGV,%3.2f,%3.2f,%3.2f', block.InputPort(1).Data, block.InputPort(2).Data, block.InputPort(3).Data);

    crc = 0;
    for n=1:length(msg)
      crc = bitxor(crc,uint8(msg(n)));
    end
    crchex = dec2hex(crc);

    cmd = sprintf('$%s*%s\n', msg, crchex);
    try
        fprintf(s, '%s', cmd, 'sync');
    catch err,
        error(['Error: Unable to send data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % SEND CMD ------------------------------------------------------------

    % READ VAL ------------------------------------------------------------
    values = '';
    try
        values = strcat(values, fscanf(s,'%s'));
    catch err
        error(['Error: Unable to read data']);
        error(['err: ' err]);
        fclose(s);
        delete(s);
    end
    % READ VAL ------------------------------------------------------------

    % PARSE VAL -----------------------------------------------------------
    dolar = strfind(values, '$');
    hviezda = strfind(values, '*');

    body = values((dolar+1):(hviezda-1));
    checksum = values((hviezda+1):end);

    intchecksum = hex2dec(checksum);
    % PARSE VAL -----------------------------------------------------------

    % CEHCKSUM ------------------------------------------------------------
    crc = 0;
    for n=1:length(body)
      crc = bitxor(crc,uint8(body(n)));
    end
    % CEHCKSUM ------------------------------------------------------------

    if (crc == intchecksum)
      if swver >= 1.10
        val = sscanf(body, '%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g');
      elseif swver >= 1.00
        val = sscanf(body, '%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g');
      else
        val = sscanf(body, '%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g,%g');
      end
      block.OutputPort(1).Data = val(1);    % TEPLOTA DPS, 
      block.OutputPort(2).Data = val(2);    % filtrovana TEPLOTA INTERNA, 
      block.OutputPort(3).Data = val(3);    % derivacia TEPLOTA INTERNA, 
      block.OutputPort(4).Data = val(4);    % filtrovana TEPLOTA EXT, 
      block.OutputPort(5).Data = val(5);    % derivacia TEPLOTA EXT, 
      block.OutputPort(6).Data = val(6);    % filtrovana SVETELNA INT. LINEARNA, 
      block.OutputPort(7).Data = val(7);    % derivacia SVETELNEJ INT. LINEARNA, 
      block.OutputPort(8).Data = val(8);    % filtrovana SVETELNA INT. LOG, 
      block.OutputPort(9).Data = val(9);    % derivacia SVETELNEJ INT LOG., 
      block.OutputPort(10).Data = val(10);  % prud ziarovky
      block.OutputPort(11).Data = val(11);  % napatie na ziatovke
      block.OutputPort(12).Data = val(12);  % prud ventilatora
      block.OutputPort(13).Data = val(13);  % napatie na ventilatore
      block.OutputPort(14).Data = val(14);  % filtrovane OTACKY, 
      block.OutputPort(15).Data = val(15);  % derivacia OTACOK
      if swver >= 1.00
        block.OutputPort(16).Data = val(16);  % pocet OTACOK od spustenia experimentu
      end
      if swver >= 1.10
        block.OutputPort(17).Data = val(17);  % perioda cyklu merania a filtrov
      end
    end
%end Outputs

%%
%% Update:
%%   Functionality    : Called to update discrete states
%%                      during simulation step
%%   Required         : No
%%   C-MEX counterpart: mdlUpdate
%%
function Update(block)
    %block.Dwork(1).Data = block.InputPort(1).Data;
%end Update

%%
%% Derivatives:
%%   Functionality    : Called to update derivatives of
%%                      continuous states during simulation step
%%   Required         : No
%%   C-MEX counterpart: mdlDerivatives
%%
function Derivatives(block)

%end Derivatives

%%
%% Terminate:
%%   Functionality    : Called at the end of simulation for cleanup
%%   Required         : Yes
%%   C-MEX counterpart: mdlTerminate
%%
function Terminate(block)
    global s;

    % SEND CMD ------------------------------------------------------------
    % posleme prikaz na ukoncenie experimentu
    fprintf(2,'End of the experiment ...\n');

    crcoff = 0;
    crcoffhex = '';

    off = 'SEE';
    for n=1:length(off)
      crcoff = bitxor(crcoff,uint8(off(n)));
    end
    crcoffhex = dec2hex(crcoff);

    cmdoff = sprintf('$%s*%s\n', off, crcoffhex);
    fprintf(s, '%s', cmdoff, 'sync');
    % SEND CMD ------------------------------------------------------------

    fclose(s);
    delete(s);
%end Terminate
 