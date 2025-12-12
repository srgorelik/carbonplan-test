const path = require('path')

//// MODULE ALIASES ////
const resolve = (p) => path.resolve(__dirname, p)

const aliases = {
  '@components': resolve('./components'),
  '@constants': resolve('./constants'),
  '@utils': resolve('./utils'),
}

//// MDX ////
const withMDX = require('@next/mdx')({
  extension: /\.mdx?$/,
})

//// ASSET PREFIX (opt-in) ////
// Default: serve assets from the same host (works locally + Cloud Run).
// Only set ASSET_PREFIX if you're actually hosting _next assets elsewhere.
const assetPrefix = process.env.ASSET_PREFIX || ''

//// EXPORT ////
module.exports = withMDX({
  pageExtensions: ['jsx', 'js', 'md', 'mdx'],
  assetPrefix,

  webpack: (config) => {
    config.resolve.alias = {
      ...config.resolve.alias,
      ...aliases,
    }

    config.resolve.alias['react'] = path.resolve(__dirname, 'node_modules', 'react')
    config.resolve.alias['theme-ui'] = path.resolve(__dirname, 'node_modules', 'theme-ui')

    return config
  },
})
