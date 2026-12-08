目标待办 PWA 云端版
====================

文件清单
- index.html：应用页面和功能
- config.js：Supabase 项目连接信息（需要你填写）
- manifest.json：安装到手机桌面的应用信息
- service-worker.js：静态页面缓存与版本更新
- icon.png：应用图标
- supabase-setup.sql：数据库表和权限策略

已经包含的调整
1. 月目标可新增、删除、勾选完成；完成后文字划线。
2. 删除所有“例如”示例占位文字。
3. 删除顶部应用标题栏和顶部三页导航，只保留底部导航。
4. 加入 Supabase 邮箱/密码账号与云端同步。不同设备登录同一账号即可看到同一份数据。
5. 未完成月目标在进入下个月时自动复制到下月；未完成待办超过原结束日期后会自动延长到当天，后续每天继续显示，直到完成或删除。
6. 日历使用七列等宽网格，修正窄屏最后一列显示；可以点击日期、点左右箭头，或在日历区域左右滑动切换月份。

一、创建 Supabase 云端项目
1. 创建 Supabase 项目。
2. 在项目设置/API Keys 中复制 Project URL 和 Publishable key（旧版项目可用 anon public key）。
3. 打开 config.js，替换下方两项：
   url: "https://YOUR_PROJECT_REF.supabase.co"
   anonKey: "YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY"
   只能使用公开 Publishable / anon key；绝对不要使用 service_role / secret key。
4. 在 Supabase Dashboard -> SQL Editor 中打开并执行 supabase-setup.sql。
5. 根据 Supabase Auth 的邮箱验证设置，注册后可能需要先点击邮箱验证链接，再回到应用登录。

二、上传到 GitHub Pages
把以下 5 个运行文件放在 goal-todo-app 仓库根目录：
index.html、config.js、manifest.json、service-worker.js、icon.png。
supabase-setup.sql 和 README.txt 也可以一并上传，便于日后维护。
提交后继续使用原来的 GitHub Pages 网址，不需要重新创建网址或重新安装桌面图标。

三、使用云端同步
1. 第一台设备打开原网址，注册邮箱和密码并登录。
2. 如果当前浏览器已有旧版本地记录、云端还没有记录，应用会首次上传旧记录。
3. 其他手机/电脑浏览器打开同一个网址，登录同一个账号，即可加载云端数据。
4. 应用在打开期间大约每 18 秒检查一次其他设备的更新；本机每次更改会自动上传。

四、顺延规则
- 未完成月目标：进入下个月时复制到下月，上一月记录保留；下月的完成状态独立计算。若继续未完成，再进入下下月时会继续顺延，不会重复复制同一来源。
- 未完成每日待办：原计划结束日期过去后，自动把结束日期延长到今天，因此今天以及之后的日期仍会显示该任务。多日任务也适用。

重要说明
- 云端记录按账号隔离。其他设备必须登录同一个账号才能查看。
- 浏览器仍保留本地缓存以支持离线查看；离线新增的更改会在重新联网后尝试上传。
- 当前跨设备同步采用约 18 秒轮询。两台设备同时编辑同一份数据时，采用后提交者覆盖先提交者的方式；不建议同时编辑同一条目标或待办。
- Supabase 的 Publishable / anon key 本来就会放在网页端，真正的权限保护由 SQL 中的 Row Level Security 策略完成。不要把 service_role / secret key 放到 config.js。
