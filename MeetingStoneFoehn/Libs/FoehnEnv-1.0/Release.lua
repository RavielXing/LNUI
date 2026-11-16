-- 插件的最后一个文件：BuildEnv、BuildModule 只在本插件加载期间用，到这里还给加载前的主人
-- （加载前没有就清掉）。必须排在 Load.xml 最后，之后的文件就没有 BuildEnv 可用了。
LibStub('FoehnEnv-1.0'):ReleaseGlobals()
