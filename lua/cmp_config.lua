local cmp = require('cmp')
local luasnip = require('luasnip')

-- 加载代码片段
require("luasnip.loaders.from_vscode").lazy_load()

cmp.setup({
  -- 1. 代码片段扩展配置
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },

  -- 2. 补全源配置 (优先级从上到下)
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },    -- LSP 服务器提供的智能补全
    { name = 'luasnip' },     -- 代码片段
    { name = 'buffer' },      -- 当前文件中的单词
    { name = 'path' },        -- 文件路径
  }),

  -- 3. 按键映射 (在插入模式下)
  mapping = cmp.mapping.preset.insert({
    ['<C-b>'] = cmp.mapping.scroll_docs(-4), -- 向上滚动文档
    ['<C-f>'] = cmp.mapping.scroll_docs(4),  -- 向下滚动文档
    
    ['<C-Space>'] = cmp.mapping.complete(),  -- 手动触发补全
    
    ['<C-e>'] = cmp.mapping.abort(),         -- 取消补全
    
    ['<CR>'] = cmp.mapping.confirm({ select = true }), -- 确认选择 (select=true 表示即使没选中也确认第一个)
    
    -- Tab 键行为：如果菜单存在则选择下一项，否则展开片段或跳位
    ['<Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { 'i', 's' }),

    -- Shift+Tab：选择上一项或跳回上一个片段位置
    ['<S-Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { 'i', 's' }),
  }),

  -- 4. 排序规则 (可选，优化补全项顺序)
  sorting = {
    comparators = {
      cmp.config.compare.offset,
      cmp.config.compare.exact,
      cmp.config.compare.score,
      cmp.config.compare.recently_used,
      cmp.config.compare.kind,
      cmp.config.compare.sort_text,
      cmp.config.compare.length,
      cmp.config.compare.order,
    },
  },
  
  -- 5. 窗口外观 (可选)
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
})

