// An existing PR can take time to reach the catalog. Check both before submitting.
module.exports = async function getSubmissionTitle(github, core, version) {
  const repo = { owner: 'microsoft', repo: 'winget-pkgs' }
  const id = 'zkelo.FolderDock'
  let isNewPackage = false
  try {
    const { data } = await github.rest.repos.getContent({
      ...repo, path: 'manifests/z/zkelo/FolderDock'
    })
    if (data.some(item => item.name === version)) {
      core.info(id + ' ' + version + ' is already in WinGet.')
      return
    }
  } catch (error) {
    if (error.status !== 404) throw error
    isNewPackage = true
  }

  const { data } = await github.rest.search.issuesAndPullRequests({
    q: 'repo:microsoft/winget-pkgs is:pr is:open in:title "zkelo.FolderDock"',
    per_page: 100
  })
  if (data.incomplete_results || data.total_count > data.items.length) {
    throw new Error('Cannot rule out a duplicate WinGet submission.')
  }
  const exactVersion = new RegExp('(^|[^0-9.])' + version.replaceAll('.', '\\.') + '($|[^0-9.])')
  const existing = data.items.find(pr => exactVersion.test(pr.title))
  if (existing) {
    core.info('Already submitted: ' + existing.html_url)
    return
  }
  const title = isNewPackage ? 'New package: ' + id + ' version ' + version : 'Update: ' + id + ' to ' + version
  core.setOutput('title', title)
}
