local addonName, T = ...;

TTT = 123;

T._LoadedFiles = {};

T._LoadedFiles["Dcr_preload.lua"] = false;


T._OriginalDebugHandler = geterrorhandler();


T._LoadedFiles["Dcr_preload.lua"] = "2.9.0-RC4";
