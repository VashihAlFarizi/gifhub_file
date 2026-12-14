--
-- bianp: 启动流程, 初始基础的基础, 我打算就是创建一些全局的命名空间
-- 因为用LuaDll来创建太丑了
--
print('boot...')

LTConfig = {
	Game = {

	}
}

-- function print_globals()
-- 	local i = 0
-- 	for k, v in pairs(_G) do
-- 		print(k, v)
-- 		i = i + 1
-- 	end
-- 	print('global vars: ', i)
-- end
