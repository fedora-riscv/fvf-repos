NAME    := fvf-repos
VERSION := $(shell sed -n 's/^Version: *//p' $(NAME).spec)
TOP     := $(CURDIR)/build/rpm
IMAGE   := fvf-config-build
DOCKER  := docker run --rm -v $(CURDIR):/p -w /p $(IMAGE)

.PHONY: image tarball srpm rpm lint test clean

tarball:
	mkdir -p $(TOP)/SOURCES
	git archive --format=tar.gz --prefix=$(NAME)-$(VERSION)/ \
	  -o $(TOP)/SOURCES/$(NAME)-$(VERSION).tar.gz HEAD

# srpm and rpm run in the container so they use Fedora's rpm macros
srpm: tarball
	$(DOCKER) rpmbuild -bs --define "_topdir /p/build/rpm" $(NAME).spec

rpm: srpm
	$(DOCKER) sh -c 'rpmbuild --rebuild --define "_topdir /p/build/rpm" \
	  /p/build/rpm/SRPMS/$(NAME)-$(VERSION)-*.src.rpm'

lint:
	$(DOCKER) sh -c 'rpmlint -r $(NAME).rpmlintrc $(NAME).spec build/rpm/SRPMS/*.src.rpm build/rpm/RPMS/noarch/*.rpm'

test: rpm
	for r in 44 45; do docker run --rm -v $(CURDIR):/p:ro registry.fedoraproject.org/fedora:$$r /p/tools/test.sh || exit 1; done

clean:
	rm -rf build
