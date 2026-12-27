return {
  -- Statusline
  {
    'itchyny/lightline.vim',
    lazy = false,
    init = function()
      vim.g.lightline = {
        colorscheme = 'one',
        -- Add any other lightline configuration options here
      }
    end
  },
  
}
