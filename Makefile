MODULES := modules/service modules/tenant modules/grants
EXAMPLES := examples/complete-multi-tenant/01-service examples/complete-multi-tenant/02-tenants examples/self-hosted-rbac

.PHONY: fmt fmt-check validate test lint clean

fmt:
	terraform fmt -recursive

fmt-check:
	terraform fmt -check -recursive -diff

validate:
	@for dir in $(MODULES) $(EXAMPLES); do \
		echo "==> Validating $$dir"; \
		(cd $$dir && terraform init -backend=false -input=false >/dev/null && terraform validate) || exit 1; \
	done

test:
	@for dir in $(MODULES); do \
		echo "==> Testing $$dir"; \
		(cd $$dir && terraform init -backend=false -input=false >/dev/null && terraform test) || exit 1; \
	done

lint:
	@for dir in $(MODULES); do \
		echo "==> Linting $$dir"; \
		(cd $$dir && tflint --config=$$(pwd)/../../.tflint.hcl) || exit 1; \
	done

clean:
	find . -type d -name ".terraform" -prune -exec rm -rf {} +
	find . -type f -name ".terraform.lock.hcl" -delete
