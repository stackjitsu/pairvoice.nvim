local M = {}

local function node_text(bufnr, node)
  if not node then
    return nil
  end
  return vim.treesitter.get_node_text(node, bufnr)
end

local function is_container(type_name)
  return type_name:match('function')
    or type_name:match('method')
    or type_name:match('class')
    or type_name == 'function_declaration'
    or type_name == 'method_definition'
    or type_name == 'arrow_function'
    or type_name == 'function_definition'
end

function M.current_node_context(bufnr, max_lines)
  bufnr = bufnr or 0
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr })
  if not ok or not node then
    return nil
  end

  local candidate = node
  while candidate do
    if is_container(candidate:type()) then
      local sr, sc, er, ec = candidate:range()
      local lines = er - sr + 1
      if not max_lines or lines <= max_lines then
        return {
          type = candidate:type(),
          start_line = sr + 1,
          end_line = er + 1,
          text = node_text(bufnr, candidate),
        }
      end
    end
    candidate = candidate:parent()
  end

  return nil
end

return M
