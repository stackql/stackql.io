---
title: MCP Tools
hide_title: false
hide_table_of_contents: true
slug: /mcp
keywords:
  - stackql
  - mcp
  - model context protocol
  - tools
description: All tools exposed by the StackQL MCP server, grouped by purpose
image: "/img/stackql-featured-image.png"
---

import DocCardList from '@theme/DocCardList';
import ThemedImage from '@theme/ThemedImage';
import React from 'react';
import { FaGithub, FaRobot } from 'react-icons/fa';
import badgeStyles from '@site/docs/mcp/badges.module.css';

{/* MCP Tool Map - single source of truth */}
export const MCP_TOOL_CATEGORIES = [
  {
    id: 'server',
    name: 'Server',
    tools: [
      {
        name: 'server_info',
        href: '/mcp/server_info',
        description: 'Identity and runtime of the connected MCP server'
      },
      {
        name: 'reload_credentials',
        href: '/mcp/reload_credentials',
        description: 'Re-source credentials from the --env.file file and report per-provider status'
      }
    ]
  },
  {
    id: 'discovery',
    name: 'Discovery',
    tools: [
      {
        name: 'list_providers',
        href: '/mcp/list_providers',
        description: 'Providers pulled into the local StackQL cache'
      },
      {
        name: 'list_services',
        href: '/mcp/list_services',
        description: 'Services available under a provider'
      },
      {
        name: 'list_resources',
        href: '/mcp/list_resources',
        description: 'Resources available under a provider.service'
      },
      {
        name: 'list_methods',
        href: '/mcp/list_methods',
        description: 'Access methods available for a resource'
      },
      {
        name: 'describe_method',
        href: '/mcp/describe_method',
        description: 'Typed I/O contract of one access method: inputs and output fields, expanded by depth or path'
      }
    ]
  },
  {
    id: 'registry',
    name: 'Registry',
    tools: [
      {
        name: 'list_registry',
        href: '/mcp/list_registry',
        description: 'Providers and versions available in the registry'
      },
      {
        name: 'pull_provider',
        href: '/mcp/pull_provider',
        description: 'Install a provider from the registry into the local cache'
      }
    ]
  },
  {
    id: 'query-library',
    name: 'Query Library',
    tools: [
      {
        name: 'query_library_search',
        href: '/mcp/query_library_search',
        description: 'Find curated query templates by intent, provider, service or tags'
      },
      {
        name: 'query_library_get',
        href: '/mcp/query_library_get',
        description: 'Retrieve a template and validate parameters to render SQL without executing it'
      }
    ]
  },
  {
    id: 'query',
    name: 'Query',
    tools: [
      {
        name: 'validate_select_query',
        href: '/mcp/validate_select_query',
        description: 'Parse and plan a SELECT without executing it'
      },
      {
        name: 'run_select_query',
        href: '/mcp/run_select_query',
        description: 'Execute a SELECT against a provider'
      }
    ]
  },
  {
    id: 'mutation',
    name: 'Mutation & Lifecycle',
    tools: [
      {
        name: 'run_mutation_query',
        href: '/mcp/run_mutation_query',
        description: 'Run INSERT, UPDATE, REPLACE, or DELETE against a provider'
      },
      {
        name: 'run_lifecycle_operation',
        href: '/mcp/run_lifecycle_operation',
        description: 'Execute a StackQL EXEC lifecycle operation'
      }
    ]
  },
  {
    id: 'files',
    name: 'Files (extension)',
    tools: [
      {
        name: 'attach_policy_document',
        href: '/mcp/attach_policy_document',
        description: 'Attach a policy or compliance document as an MCP resource (files extension only)'
      }
    ]
  }
];

{/* Custom TOC - generated from the tool map */}
export const CustomTOC = () => {
  return (
    <div className="table-of-contents table-of-contents__left-border">
      <ul className="toc-headings">
        {MCP_TOOL_CATEGORIES.map(category => (
          <li key={category.id}>
            <a href={`#${category.id}`}>{category.name}</a>
            <ul>
              {category.tools.map(tool => (
                <li key={tool.name}>
                  <a href={tool.href}>{tool.name}</a>
                </li>
              ))}
            </ul>
          </li>
        ))}
      </ul>
    </div>
  );
};

{/* Main content rendered from the tool map */}
export const ToolContent = () => {
  return (
    <>
      <blockquote>
        These are the tools exposed by the StackQL <a href="/command-line-usage/mcp">MCP server</a>.  Availability of mutation and lifecycle tools depends on the server mode (<code>read_only</code>, <code>safe</code>, <code>delete_safe</code>, <code>full_access</code>). For information on installing the MCP server locally see <a href="/installing-stackql#prebuilt-mcpb-bundle">here</a>.
      </blockquote>

      {MCP_TOOL_CATEGORIES.map(category => (
        <div key={category.id}>
          <h2 id={category.id}>{category.name}</h2>
          <DocCardList
            items={category.tools.map(tool => ({
              type: 'link',
              label: tool.name,
              href: tool.href,
              description: tool.description,
              customProps: { iconComponent: <FaRobot size={18} className="homeCardIcon" /> }
            }))}
          />
        </div>
      ))}
    </>
  );
};

<div className="row">
  <div className="col col--9">
    <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '12px', marginBottom: '1rem' }}>
      <a href="https://claude.ai/directory/ant.dir.gh.stackql.stackql" target="_blank" rel="noopener noreferrer" style={{ display: 'inline-flex' }}>
        <ThemedImage
          alt="StackQL MCP Server - Listed on Claude AI Directory"
          width="220"
          height="54"
          sources={{
            light: 'https://www.claudeai.directory/badge/stackql-mcp-server',
            dark: 'https://www.claudeai.directory/badge/stackql-mcp-server?theme=dark',
          }}
        />
      </a>
      <a
        href="https://github.com/mcp?search=stackql"
        target="_blank"
        rel="noopener noreferrer"
        className={badgeStyles.badge}
      >
        <FaGithub size={28} aria-hidden="true" />
        <span className={badgeStyles.label}>
          <span className={badgeStyles.eyebrow}>LISTED ON</span>
          <strong className={badgeStyles.title}>GitHub MCP Registry</strong>
        </span>
      </a>
    </div>
    <ToolContent />
  </div>
  <div className="col col--3">
    <CustomTOC />
  </div>
</div>
